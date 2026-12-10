import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../../../../core/debug/debug_switches.dart';
import '../services/read_state_storage_service.dart';

/// How long every mock call takes: 5 s, as the brief asks, so the loading
/// skeleton is easy to see. (One line of the brief says half a second; the
/// README explains the choice.)
const kMockDelay = Duration(seconds: 5);

const _assetPath = 'assets/mock/notices.json';

/// A fake notices server that lives inside Dio, so the app's real network
/// code (Dio, error mapping, JSON parsing) runs exactly as it would against
/// a real API.
///
/// It reads `assets/mock/notices.json` once and keeps read flags in memory:
/// after a successful save, the next GET returns the new state. On startup
/// it also takes what the phone has saved as read or unread, so the server
/// and the phone agree after an app restart.
///
/// Failures only come from the debug switches (one failed load or save) and
/// from having no network connection.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required this._switches,
    required this._isOnline,
    required this._loadSavedState,
    Future<String> Function()? loadAsset,
    this.delay = kMockDelay,
  }) : _loadAsset = loadAsset ?? (() => rootBundle.loadString(_assetPath));

  final DebugSwitches _switches;
  final Future<bool> Function() _isOnline;
  final Future<SavedReadState> Function() _loadSavedState;
  final Future<String> Function() _loadAsset;
  final Duration delay;

  /// Loaded on the first request and shared by every later one, including
  /// requests that arrive while the first load is still running.
  Future<_MockDatabase>? _database;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // The app never cancels requests, so cancelFuture is not watched.
    final route = _Route.match(options.method, options.uri.pathSegments);

    await Future<void>.delayed(delay);

    // Checked after the delay, so Retry in airplane mode shows the loading
    // state again before the error comes back.
    if (!await _isOnline()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No network connection (mock API)',
      );
    }

    if (route == null) return _json(404, {'error': 'not_found'});

    // A switch is used up only by a request that reaches a real route while
    // online, so an offline attempt or a typo doesn't swallow it.
    final failOnce = route.isSave
        ? _switches.takeFailNextSave()
        : _switches.takeFailNextLoad();
    if (failOnce) return _json(500, {'error': 'debug_failure'});

    final database = await _loadDatabase();

    // Built after the delay, so the answer reflects any save that finished
    // while this request was waiting.
    return switch (route) {
      _ListNotices() => _listNotices(
        database,
        options.uri.queryParameters['filter'],
      ),
      _MarkRead(:final id) => _setRead(database, id, isRead: true),
      _MarkUnread(:final id) => _setRead(database, id, isRead: false),
      _MarkAllRead() => _json(200, {'updated': database.markAllRead()}),
    };
  }

  /// [filter] is null for every notice or `unread` for unread ones only.
  ResponseBody _listNotices(_MockDatabase database, String? filter) {
    final onlyUnread = filter == 'unread';
    if (filter != null && !onlyUnread) {
      return _json(400, {'error': 'unknown_filter'});
    }
    final visible = database.noticesJson(onlyUnread: onlyUnread);
    return _json(200, {
      'server_time': database.serverTime,
      // EMPTY-STATE TOGGLE: comment out the next line and uncomment the one
      // after it to see the empty state.
      'notices': visible,
      // 'notices': <Object>[],
    });
  }

  ResponseBody _setRead(
    _MockDatabase database,
    String id, {
    required bool isRead,
  }) {
    if (!database.setRead(id, isRead: isRead)) {
      return _json(404, {'error': 'not_found'});
    }
    return _json(200, {'id': id, 'is_read': isRead});
  }

  Future<_MockDatabase> _loadDatabase() {
    return _database ??=
        () async {
          final json = jsonDecode(await _loadAsset()) as Map<String, dynamic>;
          return _MockDatabase(json, await _loadSavedState());
        }()
        // A failed load is forgotten, so the next request tries again
        // instead of failing forever.
        .catchError((Object error) {
          _database = null;
          throw error;
        });
  }

  static ResponseBody _json(int status, Map<String, Object?> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The mock server's in-memory state.
class _MockDatabase {
  _MockDatabase(Map<String, dynamic> json, SavedReadState saved)
    : serverTime = json['server_time'] as String,
      _notices = [
        for (final notice
            in (json['notices'] as List).cast<Map<String, dynamic>>())
          {
            ...notice,
            if (saved.read.contains(notice['id'])) 'is_read': true,
            if (saved.unread.contains(notice['id'])) 'is_read': false,
          },
      ];

  final String serverTime;
  final List<Map<String, dynamic>> _notices;

  /// Fresh copies, so nothing outside can change the server's state.
  List<Map<String, dynamic>> noticesJson({required bool onlyUnread}) => [
    for (final notice in _notices)
      if (!onlyUnread || notice['is_read'] == false) {...notice},
  ];

  /// Returns false if there is no notice with [id].
  bool setRead(String id, {required bool isRead}) {
    for (final notice in _notices) {
      if (notice['id'] == id) {
        notice['is_read'] = isRead;
        return true;
      }
    }
    return false;
  }

  /// Returns how many notices changed from unread to read.
  int markAllRead() {
    var updated = 0;
    for (final notice in _notices) {
      if (notice['is_read'] == false) {
        notice['is_read'] = true;
        updated++;
      }
    }
    return updated;
  }
}

/// The endpoints the mock serves: the brief's four, plus mark unread for
/// the swipe. Anything else is a 404.
sealed class _Route {
  const _Route();

  bool get isSave => this is! _ListNotices;

  static _Route? match(String method, List<String> path) {
    return switch ((method.toUpperCase(), path)) {
      ('GET', ['notices']) => const _ListNotices(),
      ('POST', ['notices', 'read-all']) => const _MarkAllRead(),
      ('POST', ['notices', final id, 'read']) => _MarkRead(id),
      ('POST', ['notices', final id, 'unread']) => _MarkUnread(id),
      _ => null,
    };
  }
}

final class _ListNotices extends _Route {
  const _ListNotices();
}

final class _MarkRead extends _Route {
  const _MarkRead(this.id);
  final String id;
}

final class _MarkUnread extends _Route {
  const _MarkUnread(this.id);
  final String id;
}

final class _MarkAllRead extends _Route {
  const _MarkAllRead();
}
