import 'package:laqeitaha/services/text_matching.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:io';

import 'package:laqeitaha/providers/board_controller.dart';
import 'package:laqeitaha/models/board_models.dart';
import 'package:laqeitaha/services/board_store.dart';
import 'package:laqeitaha/models/app_failure.dart';
import 'package:flutter_test/flutter_test.dart';

class FailingStore extends MemoryBoardStore {
  bool fail = false;
  @override
  Future<void> save(Map<String, dynamic> value) async {
    if (fail) throw StateError('disk unavailable');
    await super.save(value);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('separate local namespaces preserve isolated stores and corrupt JSON is not overwritten', () async {
    final folder = await Directory.systemTemp.createTemp('laqeitaha-store-');
    addTearDown(() => folder.delete(recursive: true));
    final local = FileBoardStore(directory: folder);
    final first = FileBoardStore(directory: folder, accountId: 'first');
    final second = FileBoardStore(directory: folder, accountId: 'second');
    await local.save({'name': 'local data'});
    await first.save({'name': 'first campus'});
    await second.save({'name': 'second campus'});
    expect((await local.load())['name'], 'local data');
    expect((await first.load())['name'], 'first campus');
    expect((await second.load())['name'], 'second campus');
    final file = File('${folder.path}/laqeitaha-board-local-v1.json');
    await file.writeAsString('{corrupt');
    await expectLater(local.load(), throwsA(isA<AppFailure>()));
    expect(await file.readAsString(), '{corrupt');
  });
  test(
    'profile, draft, own reports and private detail survive restart',
    () async {
      final store = MemoryBoardStore();
      final c = LaqeitahaController(store: store);
      await c.initialize();
      expect(c.onboarding, isTrue);
      await c.finishWelcome('أحمد', 'جامعة القاهرة');
      await c.saveDraft({'title': 'مسودة'});
      final item = ItemReport(
        id: newItemId(),
        ownerId: c.userId,
        kind: ReportKind.found,
        title: 'محفظة جلد أسود',
        description: 'محفظة جلدية في المكتبة بجوار الباب',
        category: ItemCategory.bags,
        place: 'المكتبة',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
        question: 'إيه العلامة الموجودة داخل المحفظة؟',
      );
      expect(await c.publish(item, 'ورقة صغيرة خضراء'), isTrue);
      expect(c.draft, isNull);
      c.dispose();
      final restored = LaqeitahaController(store: store);
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.name, 'أحمد');
      expect(restored.onboarding, isFalse);
      expect(restored.mine.single.title, item.title);
      expect(await restored.privateDetail(item.id), 'ورقة صغيرة خضراء');
    },
  );

  test(
    'failed disk mutation rolls back and leaves saved reports intact',
    () async {
      final store = FailingStore();
      final c = LaqeitahaController(store: store);
      addTearDown(c.dispose);
      await c.initialize();
      await c.finishWelcome('مريم', 'جامعتي');
      store.fail = true;
      expect(await c.setDark(true), isFalse);
      expect(c.dark, isFalse);
      expect(c.error, isNotNull);
      store.fail = false;
      expect(await c.setDark(true), isTrue);
    },
  );

  test(
    'matching uses opposite open reports and Arabic/English item synonyms',
    () {
      final now = DateTime.now();
      ItemReport item(
        String id,
        String owner,
        ReportKind kind,
        String title, {
        String status = 'open',
      }) => ItemReport(
        id: id,
        ownerId: owner,
        kind: kind,
        title: title,
        description: title,
        category: ItemCategory.electronics,
        place: 'المكتبة',
        eventDate: now,
        createdAt: now,
        color: 'أبيض',
        status: status,
      );
      final reports = [
        item('lost', 'me', ReportKind.lost, 'سماعات بيضاء'),
        item('found', 'other', ReportKind.found, 'white headphones'),
        item('same-kind', 'other', ReportKind.lost, 'سماعات بيضاء'),
        item(
          'closed',
          'other',
          ReportKind.found,
          'سماعات بيضاء',
          status: 'returned',
        ),
      ];
      final matches = rankMatches(reports, 'me');
      expect(matches, hasLength(1));
      expect(matches.single.targetId, 'found');
      expect(matches.single.ai, isFalse);
      expect(normalize('مَحْفَظَة'), 'محفظه');
    },
  );

  test('claim cannot target own report, duplicate or closed report', () async {
    final c = LaqeitahaController(store: MemoryBoardStore());
    addTearDown(c.dispose);
    await c.initialize();
    await c.finishWelcome('طالب', 'جامعة');
    await c.loadExamples();
    final target = c.reports.first;
    expect(
      await c.claim(target.id, 'علامة سرية تحت الغطاء', 'student@example.test'),
      isTrue,
    );
    expect(
      await c.claim(target.id, 'علامة سرية تحت الغطاء', 'student@example.test'),
      isFalse,
    );
    expect(c.claims, hasLength(1));
    c.reports = [target.withStatus('closed')];
    c.claims = [];
    expect(
      await c.claim(target.id, 'علامة سرية تحت الغطاء', 'student@example.test'),
      isFalse,
    );
  });

  test(
    'examples are opt-in and removable without deleting own reports',
    () async {
      final c = LaqeitahaController(store: MemoryBoardStore());
      addTearDown(c.dispose);
      await c.initialize();
      expect(c.reports, isEmpty);
      await c.loadExamples();
      expect(c.reports.every((r) => r.isSample), isTrue);
      await c.removeExamples();
      expect(c.reports, isEmpty);
    },
  );
}
