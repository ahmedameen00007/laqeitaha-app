import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:laqeitaha/models/board_models.dart';
import 'package:laqeitaha/models/genia_models.dart';
import 'package:laqeitaha/models/app_failure.dart';
import 'package:laqeitaha/services/genia_search_service.dart';
import 'package:laqeitaha/services/genia_settings_store.dart';

ItemReport candidate(
  String id, {
  String owner = 'finder',
  String status = 'open',
}) => ItemReport(
  id: id,
  ownerId: owner,
  kind: ReportKind.lost,
  title: 'سماعات بيضاء',
  description: 'سماعات لاسلكية بيضاء قرب المكتبة',
  category: ItemCategory.electronics,
  place: 'المكتبة',
  eventDate: DateTime.now(),
  createdAt: DateTime.now(),
  status: status,
  question: 'DO_NOT_SEND_QUESTION',
  photo: 'DO_NOT_SEND_PHOTO',
);

Map<String, dynamic> geniaReply(List<Map<String, dynamic>> matches) => {
  'candidates': [
    {
      'content': {
        'parts': [
          {
            'text': jsonEncode({'matches': matches}),
          },
        ],
      },
    },
  ],
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  const settings = GeniaSettings(
    credentials: [
      GeniaCredential(key: 'test-only-key-one', project: 'project-one'),
      GeniaCredential(key: 'test-only-key-two', project: 'project-one'),
      GeniaCredential(key: 'test-only-key-three', project: 'project-two'),
    ],
  );

  test('429 blocks the project, skips its sibling key, and uses a distinct configured project', () async {
    final calls = <String>[];
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final key = options.headers['x-goog-api-key'] as String;
          calls.add(key);
          if (key == 'test-only-key-one') {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response(
                  requestOptions: options,
                  statusCode: 429,
                  headers: Headers.fromMap({
                    'retry-after': ['120'],
                  }),
                ),
              ),
            );
          } else {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: geniaReply([
                  {
                    'id': 'real',
                    'reasons': ['description'],
                  },
                ]),
              ),
            );
          }
        },
      ),
    );
    final service = GeniaSearchService(dio: dio);
    addTearDown(service.dispose);
    final result = await service.search(
      'سماعات بيضاء عند المكتبة',
      [candidate('real')],
      'searcher',
      settings,
    );
    expect(calls, ['test-only-key-one', 'test-only-key-three']);
    expect(result.keySlot, 2);
    expect(result.hits.single.reportId, 'real');
    // A fresh service must still respect the persisted Retry-After.
    final again = GeniaSearchService(
      dio: Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (o, h) {
              calls.add(o.headers['x-goog-api-key'] as String);
              h.resolve(
                Response(
                  requestOptions: o,
                  statusCode: 200,
                  data: geniaReply([]),
                ),
              );
            },
          ),
        ),
    );
    addTearDown(again.dispose);
    await again.search(
      'سماعات بيضاء عند المكتبة',
      [candidate('real')],
      'searcher',
      settings,
    );
    expect(calls.last, 'test-only-key-three');
  });

  test('direct Genia request exposes only public fields and accepts real unique report IDs', () async {
    late RequestOptions request;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            request = o;
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: 200,
                data: geniaReply([
                  {
                    'id': 'invented',
                    'reasons': ['description'],
                  },
                  {
                    'id': 'real',
                    'reasons': ['description', 'contact:12345', 'description'],
                  },
                  {
                    'id': 'real',
                    'reasons': ['color'],
                  },
                  {
                    'id': 'mine',
                    'reasons': ['type'],
                  },
                  {
                    'id': 'closed',
                    'reasons': ['type'],
                  },
                ]),
              ),
            );
          },
        ),
      );
    final service = GeniaSearchService(dio: dio);
    addTearDown(service.dispose);
    final result = await service.search(
      'سماعات بيضاء عند المكتبة',
      [
        candidate('real'),
        candidate('mine', owner: 'searcher'),
        candidate('closed', status: 'closed'),
      ],
      'searcher',
      settings,
    );
    expect(request.method, 'POST');
    expect(
      request.uri.toString(),
      'https://generativelanguage.googleapis.com/v1beta/models/$defaultGeniaModel:generateContent',
    );
    final body = jsonEncode(request.data);
    expect(body, isNot(contains('DO_NOT_SEND')));
    expect(body, isNot(contains('owner_id')));
    expect(body, isNot(contains('private_detail')));
    expect(result.hits.map((h) => h.reportId), ['real']);
    expect(result.hits.single.reasons, ['وصف قريب']);
  });

  test('exhausted same-project keys do not generate repeated retries or fake success', () async {
    var calls = 0;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            calls++;
            h.reject(
              DioException(
                requestOptions: o,
                type: DioExceptionType.badResponse,
                response: Response(requestOptions: o, statusCode: 429),
              ),
            );
          },
        ),
      );
    final service = GeniaSearchService(dio: dio);
    addTearDown(service.dispose);
    final sameProject = GeniaSettings(
      credentials: settings.credentials.take(2).toList(),
    );
    for (var i = 0; i < 2; i++) {
      await expectLater(
        service.search(
          'سماعات بيضاء عند المكتبة',
          [candidate('real')],
          'searcher',
          sameProject,
        ),
        throwsA(isA<AppFailure>().having((e) => e.statusCode, 'status', 429)),
      );
    }
    expect(calls, 1);
  });

  test('malformed provider output is an error, not invented results', () async {
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: 200,
                data: {'candidates': []},
              ),
            );
          },
        ),
      );
    final service = GeniaSearchService(dio: dio);
    addTearDown(service.dispose);
    await expectLater(
      service.search(
        'سماعات بيضاء عند المكتبة',
        [candidate('real')],
        'searcher',
        settings,
      ),
      throwsA(isA<AppFailure>()),
    );
  });

  test(
    'personal keys round-trip through secure store and can be cleared',
    () async {
      String? secureValue;
      final store = GeniaSettingsStore(
        read: () async => secureValue,
        write: (v) async {
          secureValue = v;
        },
      );
      await store.save(settings);
      final restored = await store.load();
      expect(restored.credentials.length, 3);
      expect(restored.credentials.first.key, 'test-only-key-one');
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
      await store.save(const GeniaSettings());
      expect((await store.load()).configured, isFalse);
    },
  );
}
