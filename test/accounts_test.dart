import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:laqeitaha/providers/board_controller.dart';
import 'package:laqeitaha/models/board_models.dart';
import 'package:laqeitaha/providers/account_providers.dart';
import 'package:laqeitaha/services/board_store.dart';
import 'package:laqeitaha/services/preferences_repository.dart';
import 'package:laqeitaha/models/app_failure.dart';
import 'package:laqeitaha/services/account_board_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('local profiles share reports while keeping identity, drafts, bookmarks and claim access separate', () async {
    final shared = MemoryBoardStore();
    Future<LaqeitahaController> open(String account) async {
      final c = LaqeitahaController(
        store: AccountBoardStore(shared, account),
        preferences: PreferencesRepository(accountId: account),
      );
      addTearDown(c.dispose);
      await c.initialize();
      return c;
    }

    final finder = await open('default');
    await finder.finishWelcome('أحمد', 'جامعة القاهرة');
    final finderId = finder.userId;
    final report = ItemReport(
      id: newItemId(),
      ownerId: finderId,
      kind: ReportKind.found,
      title: 'سماعات بيضاء',
      description: 'سماعات لاسلكية بيضاء قرب المكتبة',
      category: ItemCategory.electronics,
      place: 'المكتبة',
      eventDate: DateTime.now(),
      createdAt: DateTime.now(),
      question: 'ما العلامة الموجودة داخل الغطاء؟',
    );
    expect(await finder.publish(report, 'علامة زرقاء داخل الغطاء'), isTrue);
    await finder.saveDraft({'title': 'مسودة أحمد'});
    await finder.bookmark(report.id);
    finder.dispose();

    final searcher = await open('second');
    await searcher.finishWelcome('مريم', 'جامعة القاهرة');
    expect(searcher.userId, isNot(finderId));
    expect(searcher.reports.single.id, report.id);
    expect(searcher.mine, isEmpty);
    expect(searcher.draft, isNull);
    expect(searcher.bookmarks, isEmpty);
    await expectLater(
      searcher.privateDetail(report.id),
      throwsA(isA<AppFailure>()),
    );
    expect(
      await searcher.claim(
        report.id,
        'علامة زرقاء داخل الغطاء',
        'maryam@example.test',
      ),
      isTrue,
    );
    final searcherId = searcher.userId;
    searcher.dispose();

    final unrelated = await open('third');
    await unrelated.finishWelcome('علي', 'جامعة القاهرة');
    expect(unrelated.claims, isEmpty);
    unrelated.dispose();

    final ownerAgain = await open('default');
    expect(ownerAgain.userId, finderId);
    expect(ownerAgain.draft?['title'], 'مسودة أحمد');
    expect(ownerAgain.bookmarks, contains(report.id));
    expect(ownerAgain.claims.single.claimantId, searcherId);
    expect(
      await ownerAgain.review(
        ownerAgain.claims.single,
        true,
        'المكتبة غدًا أمام مكتب الأمن',
      ),
      isTrue,
    );
    ownerAgain.dispose();
    final restored = await open('second');
    expect(restored.claims.single.status, 'approved');
    expect(restored.claims.single.message, contains('المكتبة'));
  });

  test(
    'existing local profile migrates without losing identity or board',
    () async {
      final old = MemoryBoardStore();
      final c = LaqeitahaController(store: old);
      await c.initialize();
      await c.finishWelcome('الملف الأصلي', 'جامعة القاهرة');
      final id = c.userId;
      c.dispose();
      final restored = LaqeitahaController(
        store: AccountBoardStore(old, 'default'),
      );
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.userId, id);
      expect(restored.onboarding, isFalse);
      expect(restored.name, 'الملف الأصلي');
    },
  );

  test('account selection and labels survive Riverpod restart', () async {
    final first = ProviderContainer();
    await first.read(accountsProvider.future);
    await first.read(accountsProvider.notifier).create('حساب البحث');
    final id = first.read(accountsProvider).requireValue.activeId;
    first.dispose();
    final second = ProviderContainer();
    addTearDown(second.dispose);
    final state = await second.read(accountsProvider.future);
    expect(state.activeId, id);
    expect(state.active.label, 'حساب البحث');
    await second.read(accountsProvider.notifier).select('default');
    expect(second.read(accountsProvider).requireValue.activeId, 'default');
    await expectLater(
      second.read(accountsProvider.notifier).select('missing'),
      throwsA(isA<AppFailure>()),
    );
  });
}
