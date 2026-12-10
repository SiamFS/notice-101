import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_switches.dart';
import 'package:notice_101/core/network/dio_provider.dart';
import 'package:notice_101/features/notices/data/mock/mock_notices_adapter.dart';
import 'package:notice_101/features/notices/data/services/read_state_storage_service.dart';

final _asset = File('assets/mock/notices.json').readAsStringSync();
const _unreadInAsset = {'n_001', 'n_003', 'n_006', 'n_007', 'n_010'};

void main() {
  late DebugSwitches switches;
  late bool online;
  late int assetLoads;
  late SavedReadState saved;
  late Dio dio;

  setUp(() {
    switches = DebugSwitches();
    online = true;
    assetLoads = 0;
    saved = (read: <String>{}, unread: <String>{});
    dio = createDio(
      adapter: MockNoticesAdapter(
        switches: switches,
        isOnline: () async => online,
        loadSavedState: () async => saved,
        loadAsset: () async {
          assetLoads++;
          return _asset;
        },
        delay: Duration.zero,
      ),
    );
  });

  Future<List<Map<String, dynamic>>> getNotices({String? filter}) async {
    final response = await dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: {'filter': ?filter},
    );
    return (response.data!['notices'] as List).cast<Map<String, dynamic>>();
  }

  Set<String> unreadIds(List<Map<String, dynamic>> notices) => {
    for (final n in notices)
      if (n['is_read'] == false) n['id'] as String,
  };

  Matcher dioError(DioExceptionType type, {int? status}) => isA<DioException>()
      .having((e) => e.type, 'type', type)
      .having((e) => e.response?.statusCode, 'status', status);

  group('GET /notices', () {
    test('returns server_time and all 12 notices as JSON', () async {
      final response = await dio.get<Map<String, dynamic>>('/notices');

      expect(response.statusCode, 200);
      expect(
        response.headers.value(Headers.contentTypeHeader),
        contains('application/json'),
      );
      expect(response.data!['server_time'], '2026-12-10T12:00:00+06:00');
      expect(response.data!['notices'], hasLength(12));
    });

    test('?filter=unread returns only unread notices, same shape', () async {
      final notices = await getNotices(filter: 'unread');

      expect(notices.map((n) => n['id']).toSet(), _unreadInAsset);
      expect(notices.every((n) => n['is_read'] == false), isTrue);
    });

    test('an unknown filter value is rejected with 400', () {
      expect(
        getNotices(filter: 'archived'),
        throwsA(dioError(DioExceptionType.badResponse, status: 400)),
      );
    });

    test('Bangla text survives the round trip', () async {
      final notices = await getNotices();
      expect(notices.first['title_bn'], 'ক্লাসের সময় পরিবর্তন');
    });

    test('notices saved as read on the device start out read', () async {
      saved = (read: {'n_001', 'n_003'}, unread: {});

      final unread = unreadIds(await getNotices());

      expect(unread, _unreadInAsset.difference({'n_001', 'n_003'}));
    });

    test('notices saved as unread on the device start out unread', () async {
      // n_002 and n_004 are read in the JSON file; n_999 doesn't exist.
      saved = (read: {}, unread: {'n_002', 'n_004', 'n_999'});

      final unread = unreadIds(await getNotices());

      expect(unread, {..._unreadInAsset, 'n_002', 'n_004'});
    });

    test('the JSON file is loaded once, even for parallel requests', () async {
      await Future.wait([getNotices(), getNotices()]);
      await getNotices();

      expect(assetLoads, 1);
    });

    test('if loading the file fails, the next request tries again', () async {
      var calls = 0;
      final flaky = createDio(
        adapter: MockNoticesAdapter(
          switches: switches,
          isOnline: () async => true,
          loadSavedState: () async => (read: <String>{}, unread: <String>{}),
          loadAsset: () async {
            calls++;
            if (calls == 1) throw const FileSystemException('missing');
            return _asset;
          },
          delay: Duration.zero,
        ),
      );

      await expectLater(
        flaky.get<Object>('/notices'),
        throwsA(isA<DioException>()),
      );
      final response = await flaky.get<Map<String, dynamic>>('/notices');
      expect(response.data!['notices'], hasLength(12));
    });
  });

  group('POST /notices/{id}/read', () {
    test('marks one notice read and the next GET shows it', () async {
      final response = await dio.post<Map<String, dynamic>>(
        '/notices/n_001/read',
      );

      expect(response.statusCode, 200);
      expect(response.data, {'id': 'n_001', 'is_read': true});
      expect(
        unreadIds(await getNotices()),
        _unreadInAsset.difference({'n_001'}),
      );
      expect(
        (await getNotices(filter: 'unread')).map((n) => n['id']),
        isNot(contains('n_001')),
      );
    });

    test('marking an already-read notice is a harmless 200', () async {
      final response = await dio.post<Map<String, dynamic>>(
        '/notices/n_002/read',
      );

      expect(response.data, {'id': 'n_002', 'is_read': true});
      expect(unreadIds(await getNotices()), _unreadInAsset);
    });

    test('an unknown id is a 404 and changes nothing', () async {
      await expectLater(
        dio.post<Object>('/notices/n_999/read'),
        throwsA(dioError(DioExceptionType.badResponse, status: 404)),
      );
      expect(unreadIds(await getNotices()), _unreadInAsset);
    });
  });

  group('POST /notices/{id}/unread', () {
    test('marks one notice unread and the next GET shows it', () async {
      final response = await dio.post<Map<String, dynamic>>(
        '/notices/n_002/unread',
      );

      expect(response.statusCode, 200);
      expect(response.data, {'id': 'n_002', 'is_read': false});
      expect(unreadIds(await getNotices()), {..._unreadInAsset, 'n_002'});
      expect(
        (await getNotices(filter: 'unread')).map((n) => n['id']),
        contains('n_002'),
      );
    });

    test('an unknown id is a 404 and changes nothing', () async {
      await expectLater(
        dio.post<Object>('/notices/n_999/unread'),
        throwsA(dioError(DioExceptionType.badResponse, status: 404)),
      );
      expect(unreadIds(await getNotices()), _unreadInAsset);
    });

    test('failNextSave fails it once and changes nothing', () async {
      switches.failNextSave = true;

      await expectLater(
        dio.post<Object>('/notices/n_002/unread'),
        throwsA(dioError(DioExceptionType.badResponse, status: 500)),
      );
      expect(switches.failNextSave, isFalse);
      expect(unreadIds(await getNotices()), _unreadInAsset);
    });
  });

  group('POST /notices/read-all', () {
    test('marks every notice read and reports how many changed', () async {
      final response = await dio.post<Map<String, dynamic>>(
        '/notices/read-all',
      );

      expect(response.data, {'updated': _unreadInAsset.length});
      expect(unreadIds(await getNotices()), isEmpty);
      expect(await getNotices(filter: 'unread'), isEmpty);
    });

    test('a second call has nothing left to update', () async {
      await dio.post<Object>('/notices/read-all');
      final response = await dio.post<Map<String, dynamic>>(
        '/notices/read-all',
      );

      expect(response.data, {'updated': 0});
    });
  });

  group('unknown routes', () {
    for (final (method, path) in [
      ('GET', '/unknown'),
      ('GET', '/notices/n_001/read'),
      ('GET', '/notices/read-all'),
      ('GET', '/notices/n_001/unread'),
      ('POST', '/notices'),
      ('DELETE', '/notices'),
      ('POST', '/notices/n_001/read/extra'),
    ]) {
      test('$method $path is a 404', () {
        expect(
          dio.request<Object>(path, options: Options(method: method)),
          throwsA(dioError(DioExceptionType.badResponse, status: 404)),
        );
      });
    }
  });

  group('debug switches', () {
    test('failNextLoad fails one GET, then GETs work again', () async {
      switches.failNextLoad = true;

      await expectLater(
        getNotices(),
        throwsA(dioError(DioExceptionType.badResponse, status: 500)),
      );
      expect(switches.failNextLoad, isFalse);
      expect(await getNotices(), hasLength(12));
    });

    test('failNextLoad does not affect saves', () async {
      switches.failNextLoad = true;

      await dio.post<Object>('/notices/n_001/read');

      expect(switches.failNextLoad, isTrue);
    });

    test('failNextSave fails one mark-read and changes nothing', () async {
      switches.failNextSave = true;

      await expectLater(
        dio.post<Object>('/notices/n_001/read'),
        throwsA(dioError(DioExceptionType.badResponse, status: 500)),
      );
      expect(unreadIds(await getNotices()), _unreadInAsset);

      await dio.post<Object>('/notices/n_001/read');
      expect(
        unreadIds(await getNotices()),
        _unreadInAsset.difference({'n_001'}),
      );
    });

    test(
      'failNextSave also fails mark-all, leaving every notice as it was',
      () async {
        switches.failNextSave = true;

        await expectLater(
          dio.post<Object>('/notices/read-all'),
          throwsA(dioError(DioExceptionType.badResponse, status: 500)),
        );
        expect(unreadIds(await getNotices()), _unreadInAsset);
      },
    );

    test('failNextSave does not affect loads', () async {
      switches.failNextSave = true;

      await getNotices();

      expect(switches.failNextSave, isTrue);
    });

    test('a switch is not used up by a request to an unknown route', () async {
      switches.failNextSave = true;

      await expectLater(
        dio.post<Object>('/notices/n_001/archive'),
        throwsA(dioError(DioExceptionType.badResponse, status: 404)),
      );
      expect(switches.failNextSave, isTrue);
    });
  });

  group('offline', () {
    test('every call fails with a connection error', () async {
      online = false;

      await expectLater(
        getNotices(),
        throwsA(dioError(DioExceptionType.connectionError)),
      );
      await expectLater(
        dio.post<Object>('/notices/n_001/read'),
        throwsA(dioError(DioExceptionType.connectionError)),
      );
      online = true;
      expect(unreadIds(await getNotices()), _unreadInAsset);
    });

    test('works again after reconnecting', () async {
      online = false;
      await expectLater(getNotices(), throwsA(isA<DioException>()));

      online = true;
      expect(await getNotices(), hasLength(12));
    });

    test('an offline request does not use up a debug switch', () async {
      switches.failNextLoad = true;
      online = false;

      await expectLater(
        getNotices(),
        throwsA(dioError(DioExceptionType.connectionError)),
      );
      expect(switches.failNextLoad, isTrue);
    });
  });

  group('delay', () {
    test('the default delay is the 5 seconds the brief asks for', () {
      expect(kMockDelay, const Duration(seconds: 5));
    });

    testWidgets('a response arrives only after the delay', (tester) async {
      final slow = createDio(
        adapter: MockNoticesAdapter(
          switches: switches,
          isOnline: () async => true,
          loadSavedState: () async => (read: <String>{}, unread: <String>{}),
          loadAsset: () async => _asset,
        ),
      );
      Response<Object>? response;
      slow.get<Object>('/notices').then((r) => response = r);

      await tester.pump(const Duration(seconds: 4, milliseconds: 900));
      expect(response, isNull);

      await tester.pump(const Duration(milliseconds: 200));
      expect(response?.statusCode, 200);
    });

    testWidgets('a GET answers with the state at response time, so a save '
        'that finishes while it waits is included', (tester) async {
      final slow = createDio(
        adapter: MockNoticesAdapter(
          switches: switches,
          isOnline: () async => true,
          loadSavedState: () async => (read: <String>{}, unread: <String>{}),
          loadAsset: () async => _asset,
        ),
      );
      // The save starts first and finishes at 5 s; the GET starts at 1 s
      // and finishes at 6 s.
      slow.post<Object>('/notices/n_001/read');
      await tester.pump(const Duration(seconds: 1));
      Response<Map<String, dynamic>>? load;
      slow.get<Map<String, dynamic>>('/notices').then((r) => load = r);

      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 100));

      final notices = (load!.data!['notices'] as List)
          .cast<Map<String, dynamic>>();
      expect(unreadIds(notices), isNot(contains('n_001')));
    });
  });
}
