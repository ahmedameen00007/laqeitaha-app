import 'package:laqeitaha/screens/claim_form.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:laqeitaha/app/app.dart';
import 'package:laqeitaha/providers/board_controller.dart';
import 'package:laqeitaha/screens/report_detail.dart';
import 'package:laqeitaha/services/board_store.dart';
import 'package:laqeitaha/screens/report_form.dart';
import 'package:laqeitaha/screens/campus_places_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<LaqeitahaController> fixture({bool welcome = false}) async {
  SharedPreferences.setMockInitialValues({});
  final c = LaqeitahaController(store: MemoryBoardStore());
  await c.initialize();
  if (!welcome) await c.finishWelcome('أحمد', 'جامعة القاهرة');
  return c;
}

void main() {
  testWidgets(
    'place directory returns a location filter with real report counts',
    (tester) async {
      final c = await fixture();
      addTearDown(c.dispose);
      await c.loadExamples();
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(LaqeitahaApp(controller: c));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('دليل الأماكن'));
      await tester.pumpAndSettle();
      expect(find.byType(CampusPlacesScreen), findsOneWidget);
      expect(find.textContaining('الرسم توضيحي'), findsOneWidget);
      await tester.tap(find.byTooltip('المكتبة'));
      await tester.pumpAndSettle();
      expect(find.byType(CampusPlacesScreen), findsNothing);
      await tester.scrollUntilVisible(
        find.text('1 بلاغ'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('1 بلاغ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('welcome validates profile then enters new campus product', (
    tester,
  ) async {
    final c = await fixture(welcome: true);
    addTearDown(c.dispose);
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(LaqeitahaApp(controller: c));
    await tester.pumpAndSettle();
    expect(find.text('لقّيتها'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'مريم');
    await tester.enterText(find.byType(TextFormField).at(1), 'جامعة القاهرة');
    await tester.ensureVisible(find.text('يلا نلاقيها'));
    await tester.tap(find.text('يلا نلاقيها'));
    await tester.pumpAndSettle();
    expect(find.text('استكشف'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('لسه أول الحكاية'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('لسه أول الحكاية'), findsOneWidget);
    expect(c.onboarding, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'browse filters samples and opens found claim with private fields',
    (tester) async {
      final c = await fixture();
      addTearDown(c.dispose);
      await c.loadExamples();
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(LaqeitahaApp(controller: c));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'سماعات');
      tester.testTextInput.hide();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('سماعات بيضاء بعلبتها'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('سماعات بيضاء بعلبتها'), findsOneWidget);
      await tester.ensureVisible(find.text('سماعات بيضاء بعلبتها'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('سماعات بيضاء بعلبتها'));
      await tester.pumpAndSettle();
      expect(find.byType(ReportDetail), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('جرّب طلب الاستلام'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('جرّب طلب الاستلام'));
      await tester.pumpAndSettle();
      expect(find.byType(ClaimForm), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'فيه علامة صغيرة تحت غطاء العلبة',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'student@example.test',
      );
      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('أرسل للمراجعة'));
      await tester.tap(find.text('أرسل للمراجعة'));
      await tester.pumpAndSettle();
      expect(c.claims, hasLength(1));
      expect(c.claims.single.status, 'pending');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'report form preserves draft and validates found verification fields',
    (tester) async {
      final c = await fixture();
      addTearDown(c.dispose);
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(LaqeitahaApp(controller: c));
      await tester.pumpAndSettle();
      await tester.tap(find.text('لقيت حاجة'));
      await tester.pumpAndSettle();
      expect(find.byType(ReportForm), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'محفظة جلد أسود',
      );
      await tester.tap(find.text('احفظ مسودة'));
      await tester.pumpAndSettle();
      expect(c.draft?['title'], 'محفظة جلد أسود');
      expect(c.reports, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [360.0, 430.0]) {
    testWidgets(
      'all tabs render at $width with large Arabic text and dark theme',
      (tester) async {
        final c = await fixture();
        addTearDown(c.dispose);
        await c.loadExamples();
        await c.setDark(true);
        await tester.binding.setSurfaceSize(Size(width, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        tester.platformDispatcher.textScaleFactorTestValue = 1.6;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(LaqeitahaApp(controller: c));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final tab in ['التطابقات', 'بلاغاتي', 'حسابي', 'استكشف']) {
          await tester.tap(find.text(tab).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        expect(c.reports.every((r) => r.isSample), isTrue);
      },
    );
  }
}
