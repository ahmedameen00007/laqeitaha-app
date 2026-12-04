import 'package:laqeitaha/services/network_errors.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laqeitaha/app/app.dart';
import 'package:laqeitaha/providers/board_controller.dart';
import 'package:laqeitaha/services/board_store.dart';
import 'package:laqeitaha/services/preferences_repository.dart';
import 'package:laqeitaha/models/app_failure.dart';
import 'package:laqeitaha/screens/report_form.dart';
import 'package:laqeitaha/app/routing.dart';
import 'package:laqeitaha/screens/welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'theme and bookmarks survive new controller and board instances',
    () async {
      final first = LaqeitahaController(store: MemoryBoardStore());
      await first.initialize();
      await first.loadExamples();
      final id = first.reports.first.id;
      await first.bookmark(id);
      await first.setDark(true);
      first.dispose();
      final restored = LaqeitahaController(store: MemoryBoardStore());
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.dark, isTrue);
      expect(restored.bookmarks, contains(id));
      final differentCampus = PreferencesRepository(
        accountId: 'another-account',
      );
      expect(await differentCampus.load(), isEmpty);
    },
  );

  for (final entry in {
    DioExceptionType.connectionError: FailureKind.connection,
    DioExceptionType.receiveTimeout: FailureKind.timeout,
    DioExceptionType.badResponse: FailureKind.server,
  }.entries) {
    test(
      'Dio ${entry.key.name} yields distinct actionable domain failure',
      () async {
        final failure = NetworkErrors.describe(
          DioException(
            requestOptions: RequestOptions(path: '/search'),
            type: entry.key,
            response: entry.key == DioExceptionType.badResponse
                ? Response(requestOptions: RequestOptions(), statusCode: 503)
                : null,
          ),
        );
        expect(failure.kind, entry.value);
      },
    );
  }

  testWidgets(
    'router guards deep links and passes publish kind after onboarding',
    (tester) async {
      final c = LaqeitahaController(store: MemoryBoardStore());
      await c.initialize();
      addTearDown(c.dispose);
      await tester.pumpWidget(LaqeitahaApp(controller: c));
      await tester.pumpAndSettle();
      final scope = ProviderScope.containerOf(
        tester.element(find.byType(WelcomeScreen)),
      );
      final router = scope.read(campusRouterProvider);
      router.go('/reports/private-report/claim');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/welcome');
      expect(find.byType(WelcomeScreen), findsOneWidget);
      await c.finishWelcome('مريم', 'جامعة القاهرة');
      await tester.pumpAndSettle();
      router.push('/publish?kind=found');
      await tester.pumpAndSettle();
      expect(find.byType(ReportForm), findsOneWidget);
      expect(find.text('بلاغ جديد'), findsOneWidget);
      final page = tester.widget<ReportForm>(find.byType(ReportForm));
      expect(page.initialKind?.name, 'found');
      expect(tester.takeException(), isNull);
    },
  );
}
