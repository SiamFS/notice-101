import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_switches.dart';
import 'package:notice_101/core/network/dio_provider.dart';
import 'package:notice_101/features/notices/data/services/notices_api_client.dart';
import 'package:notice_101/features/notices/data/services/read_state_storage_service.dart';
import 'package:notice_101/features/notices/data/mock/mock_notices_adapter.dart';
import 'package:notice_101/features/notices/data/repositories/notices_repository_remote.dart';
import 'package:notice_101/features/notices/domain/models/notice.dart';
import 'package:notice_101/features/notices/domain/failures.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

final _asset = File('assets/mock/notices.json').readAsStringSync();
const _unreadInAsset = {'n_001', 'n_003', 'n_006', 'n_007', 'n_010'};

/// A local store whose writes always fail, like a full disk.
class _FailingWrites extends ReadStateStorageService {
  _FailingWrites() : super(SharedPreferencesAsync());

  @override
  Future<void> addIds(Iterable<String> ids) async =>
      throw StateError('disk full');
}

void main() {
  late DebugSwitches switches;
  late bool online;
  late String asset;
  late ReadStateStorageService local;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    switches = DebugSwitches();
    online = true;
    asset = _asset;
    local = ReadStateStorageService(SharedPreferencesAsync());
  });

  /// The real stack: mock adapter → Dio → API client → repository, with
  /// an in-memory phone store. The mock server's own seed is left empty, so
  /// the tests can tell server state and phone state apart.
  NoticesRepositoryRemote build({ReadStateStorageService? localSource}) {
    final dio = createDio(
      adapter: MockNoticesAdapter(
        switches: switches,
        isOnline: () async => online,
        loadSavedReadIds: () async => {},
        loadAsset: () async => asset,
        delay: Duration.zero,
      ),
    );
    return NoticesRepositoryRemote(
      apiClient: NoticesApiClient(dio),
      readStateStorage: localSource ?? local,
    );
  }

  Set<String> unread(List<Notice> notices) => {
    for (final n in notices)
      if (!n.isRead) n.id,
  };

  group('fetchNotices', () {
    test('returns the feed with server_time and every notice', () async {
      final feed = await build().fetchNotices();

      expect(feed.serverTime, DateTime.utc(2026, 12, 10, 6));
      expect(feed.notices, hasLength(12));
      expect(unread(feed.notices), _unreadInAsset);
    });

    test('a notice saved as read on the phone shows as read, even if the '
        'server says unread', () async {
      await local.addIds({'n_001'});

      final feed = await build().fetchNotices();

      expect(unread(feed.notices), _unreadInAsset.difference({'n_001'}));
    });

    test('a notice the server says is read stays read', () async {
      final feed = await build().fetchNotices();

      expect(feed.notices.firstWhere((n) => n.id == 'n_002').isRead, isTrue);
    });

    test(
      'ids saved on the phone that are not in the feed are ignored',
      () async {
        await local.addIds({'n_999'});

        final feed = await build().fetchNotices();

        expect(feed.notices.map((n) => n.id), isNot(contains('n_999')));
        expect(unread(feed.notices), _unreadInAsset);
      },
    );

    test('an empty feed is returned as an empty list, not an error', () async {
      asset = jsonEncode({
        'server_time': '2026-12-10T12:00:00+06:00',
        'notices': <Object>[],
      });

      expect((await build().fetchNotices()).notices, isEmpty);
    });

    test('failNextLoad becomes a ServerFailure', () {
      switches.failNextLoad = true;
      expect(build().fetchNotices(), throwsA(isA<ServerFailure>()));
    });

    test('offline becomes a NetworkFailure', () {
      online = false;
      expect(build().fetchNotices(), throwsA(isA<NetworkFailure>()));
    });

    test('data the app cannot read becomes an UnknownFailure', () {
      asset = _asset.replaceFirst('"category": "classes"', '"category": "x"');
      expect(build().fetchNotices(), throwsA(isA<UnknownFailure>()));
    });
  });

  group('markRead', () {
    test('saves the id on the phone after the server confirms', () async {
      final repository = build();

      await repository.markRead('n_001');

      expect(await local.readIds(), {'n_001'});
      final feed = await repository.fetchNotices();
      expect(unread(feed.notices), _unreadInAsset.difference({'n_001'}));
    });

    test('a failed save throws and saves nothing on the phone', () async {
      switches.failNextSave = true;

      await expectLater(
        build().markRead('n_001'),
        throwsA(
          isA<ServerFailure>().having((f) => f.statusCode, 'status', 500),
        ),
      );
      expect(await local.readIds(), isEmpty);
    });

    test('offline throws a NetworkFailure and saves nothing', () async {
      online = false;

      await expectLater(
        build().markRead('n_001'),
        throwsA(isA<NetworkFailure>()),
      );
      expect(await local.readIds(), isEmpty);
    });

    test('an unknown id throws a 404 ServerFailure', () {
      expect(
        build().markRead('n_999'),
        throwsA(
          isA<ServerFailure>().having((f) => f.statusCode, 'status', 404),
        ),
      );
    });

    test('if the phone cannot save after the server confirmed, the call '
        'still succeeds (the server has it)', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();

      await expectLater(
        build(localSource: _FailingWrites()).markRead('n_001'),
        completes,
      );
    });
  });

  group('markAllRead', () {
    test(
      'saves every given id on the phone after the server confirms',
      () async {
        final repository = build();

        await repository.markAllRead(_unreadInAsset);

        expect(await local.readIds(), _unreadInAsset);
        expect(unread((await repository.fetchNotices()).notices), isEmpty);
      },
    );

    test('a failed save throws and saves nothing on the phone', () async {
      switches.failNextSave = true;

      await expectLater(
        build().markAllRead(_unreadInAsset),
        throwsA(isA<ServerFailure>()),
      );
      expect(await local.readIds(), isEmpty);
    });
  });

  group('failureFromError', () {
    final request = RequestOptions(path: '/notices');

    DioException dioError(DioExceptionType type, {int? status}) => DioException(
      requestOptions: request,
      type: type,
      response: status == null
          ? null
          : Response<Object>(requestOptions: request, statusCode: status),
    );

    test('connection problems and timeouts are network failures', () {
      for (final type in [
        DioExceptionType.connectionError,
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(
          failureFromError(dioError(type)),
          isA<NetworkFailure>(),
          reason: '$type',
        );
      }
    });

    test('an error status is a server failure with its code', () {
      expect(
        failureFromError(dioError(DioExceptionType.badResponse, status: 503)),
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 503),
      );
    });

    test('anything else is an unknown failure', () {
      for (final type in [
        DioExceptionType.cancel,
        DioExceptionType.badCertificate,
        DioExceptionType.unknown,
        DioExceptionType.transformTimeout,
      ]) {
        expect(
          failureFromError(dioError(type)),
          isA<UnknownFailure>(),
          reason: '$type',
        );
      }
      expect(failureFromError(const FormatException()), isA<UnknownFailure>());
      expect(failureFromError(ArgumentError()), isA<UnknownFailure>());
    });

    test('a Failure passes through unchanged', () {
      const failure = NetworkFailure();
      expect(failureFromError(failure), same(failure));
    });
  });
}
