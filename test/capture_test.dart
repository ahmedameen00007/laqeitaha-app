import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laqeitaha/providers/genia_providers.dart';
import 'package:laqeitaha/providers/app_providers.dart';
import 'package:laqeitaha/services/genia_settings_store.dart';
import 'package:laqeitaha/app/routing.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:laqeitaha/app/app.dart';
import 'package:laqeitaha/providers/board_controller.dart';
import 'package:laqeitaha/models/board_models.dart';
import 'package:laqeitaha/services/board_store.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('capture real Laqeitaha screens with optional sample reports', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    for (final weight in ['Regular', 'Medium', 'SemiBold']) {
      final loader = FontLoader('IBMPlexSansArabic')
        ..addFont(
          rootBundle.load(
            'assets/fonts/ibm-plex-sans-arabic/IBMPlexSansArabic-$weight.ttf',
          ),
        );
      await loader.load();
    }
    final c = LaqeitahaController(store: MemoryBoardStore());
    addTearDown(c.dispose);
    await c.initialize();
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            boardControllerProvider.overrideWith((ref) => c),
            geniaSettingsStoreProvider.overrideWithValue(
              GeniaSettingsStore(read: () async => null, write: (_) async {}),
            ),
          ],
          child: const LaqeitahaApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> save(String name) async {
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('docs/screenshots/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      expect(tester.takeException(), isNull);
    }

    await save('01-welcome');
    await c.finishWelcome('أحمد', 'جامعة القاهرة');
    await c.loadExamples();
    await c.publish(
      ItemReport(
        id: newItemId(),
        ownerId: c.userId,
        kind: ReportKind.lost,
        title: 'سماعات بيضاء بعلبتها',
        description: 'سماعات بيضاء ضاعت في المكتبة جنب الشباك',
        category: ItemCategory.electronics,
        place: 'المكتبة',
        color: 'أبيض',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      ),
      '',
    );
    await tester.pumpAndSettle();
    await save('02-explore');
    await tester.tap(find.byTooltip('دليل الأماكن'));
    await tester.pumpAndSettle();
    await save('08-places');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -410),
    );
    await tester.pumpAndSettle();
    await save('03-reports');
    await tester.tap(find.text('التطابقات').last);
    await tester.pumpAndSettle();
    await save('04-matches');
    await tester.tap(find.text('بلاغاتي').last);
    await tester.pumpAndSettle();
    await save('05-my-reports');
    await tester.tap(find.text('حسابي').last);
    await tester.pumpAndSettle();
    await save('06-profile');
    await c.setDark(true);
    await tester.pumpAndSettle();
    await save('07-dark');
    await c.setDark(false);
    await tester.pumpAndSettle();
    final scope = ProviderScope.containerOf(
      tester.element(find.text('حسابي').last),
    );
    final router = scope.read(campusRouterProvider);
    router.go('/accounts');
    await tester.pumpAndSettle();
    await save('10-accounts');
    router.go('/ai-search');
    await tester.pumpAndSettle();
    await save('11-ai-search');
    router.go('/genia-settings');
    await tester.pumpAndSettle();
    await save('12-genia-settings');
  }, skip: !const bool.fromEnvironment('CAPTURE_LAQEITAHA'));
}
