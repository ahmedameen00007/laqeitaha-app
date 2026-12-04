import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:laqeitaha/app/app.dart';
import 'package:laqeitaha/providers/board_controller.dart';
import 'package:laqeitaha/screens/report_detail.dart';
import 'package:laqeitaha/models/board_models.dart';
import 'package:laqeitaha/models/genia_models.dart';
import 'package:laqeitaha/providers/account_providers.dart';
import 'package:laqeitaha/providers/app_providers.dart';
import 'package:laqeitaha/providers/genia_providers.dart';
import 'package:laqeitaha/services/board_store.dart';
import 'package:laqeitaha/app/routing.dart';
import 'package:laqeitaha/screens/explore_screen.dart';
import 'package:laqeitaha/services/account_board_store.dart';
import 'package:laqeitaha/services/genia_search_service.dart';
import 'package:laqeitaha/services/genia_settings_store.dart';

Future<MemoryBoardStore> seedBoard() async {
  final shared = MemoryBoardStore();
  final c = LaqeitahaController(store: AccountBoardStore(shared, 'default'));
  await c.initialize();
  await c.finishWelcome('أحمد', 'جامعة القاهرة');
  await c.publish(
    ItemReport(
      id: 'published-by-ahmed',
      ownerId: c.userId,
      kind: ReportKind.lost,
      title: 'سماعات أحمد البيضاء',
      description: 'سماعات لاسلكية بيضاء ضاعت عند المكتبة',
      category: ItemCategory.electronics,
      place: 'المكتبة',
      eventDate: DateTime.now(),
      createdAt: DateTime.now(),
    ),
    '',
  );
  c.dispose();
  return shared;
}

Widget testApp(MemoryBoardStore shared, GeniaSearchService service) =>
    ProviderScope(
      overrides: [
        boardStoreProvider.overrideWith(
          (ref) => AccountBoardStore(
            shared,
            ref.watch(accountsProvider).requireValue.activeId,
          ),
        ),
        geniaSettingsStoreProvider.overrideWithValue(
          GeniaSettingsStore(
            read: () async => jsonEncode(
              const GeniaSettings(
                credentials: [
                  GeniaCredential(
                    key: 'test-only-personal-key',
                    project: 'test-project',
                  ),
                ],
              ).toJson(),
            ),
            write: (_) async {},
          ),
        ),
        geniaSearchServiceProvider.overrideWithValue(service),
      ],
      child: const LaqeitahaApp(),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'publish in profile A, switch in UI, describe in Genia, retry network error and open real report',
    (tester) async {
      final shared = await seedBoard();
      var calls = 0;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (o, h) {
              calls++;
              if (calls == 1) {
                h.reject(
                  DioException(
                    requestOptions: o,
                    type: DioExceptionType.connectionError,
                  ),
                );
              } else {
                h.resolve(
                  Response(
                    requestOptions: o,
                    statusCode: 200,
                    data: {
                      'candidates': [
                        {
                          'content': {
                            'parts': [
                              {
                                'text': jsonEncode({
                                  'matches': [
                                    {
                                      'id': 'published-by-ahmed',
                                      'reasons': ['description'],
                                    },
                                  ],
                                }),
                              },
                            ],
                          },
                        },
                      ],
                    },
                  ),
                );
              }
            },
          ),
        );
      final service = GeniaSearchService(dio: dio);
      addTearDown(service.dispose);
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(testApp(shared, service));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('تبديل الحساب'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'مريم');
      await tester.ensureVisible(find.text('أنشئ الحساب وبدّل إليه'));
      await tester.tap(find.text('أنشئ الحساب وبدّل إليه'));
      await tester.pumpAndSettle();
      expect(find.text('يلا نلاقيها'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(1), 'جامعة القاهرة');
      await tester.ensureVisible(find.text('يلا نلاقيها'));
      await tester.tap(find.text('يلا نلاقيها'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ExploreScreen)),
      );
      expect(container.read(boardControllerProvider).name, 'مريم');
      expect(container.read(boardControllerProvider).mine, isEmpty);
      await tester.tap(find.text('اوصفها لـGenia — دور بالـAI'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'علبة سماعات بيضاء صغيرة عند المكتبة',
      );
      tester.testTextInput.hide();
      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('دور على الحاجة بالـAI'));
      await tester.tap(find.text('دور على الحاجة بالـAI'));
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(container.read(geniaSearchProvider).hasError, isTrue);
      await tester.ensureVisible(find.text('إعادة المحاولة'));
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('سماعات أحمد البيضاء'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('سماعات أحمد البيضاء'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('سماعات أحمد البيضاء'));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.byType(ReportDetail), findsOneWidget);
      expect(find.text('علامتك السرية'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [360.0, 900.0]) {
    testWidgets('new AI and account screens fit $width with 1.6x Arabic text', (
      tester,
    ) async {
      final shared = await seedBoard();
      final service = GeniaSearchService();
      addTearDown(service.dispose);
      await tester.binding.setSurfaceSize(Size(width, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(testApp(shared, service));
      await tester.pumpAndSettle();
      final scope = ProviderScope.containerOf(
        tester.element(find.byType(ExploreScreen)),
      );
      final router = scope.read(campusRouterProvider);
      for (final path in ['/accounts', '/genia-settings', '/ai-search']) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
