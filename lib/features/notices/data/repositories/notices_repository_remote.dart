import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/notice.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/notices_repository.dart';
import '../services/notices_api_client.dart';
import '../services/read_state_storage_service.dart';

/// Joins the server's notices with the read state saved on the phone, and
/// turns every error into a domain [Failure].
///
/// Read state is saved on the phone only after the server confirms, so a
/// failed save leaves nothing behind to undo.
class NoticesRepositoryRemote implements NoticesRepository {
  NoticesRepositoryRemote({
    required this._apiClient,
    required this._readStateStorage,
  });

  final NoticesApiClient _apiClient;
  final ReadStateStorageService _readStateStorage;

  @override
  Future<NoticeFeed> fetchNotices() async {
    // Started first so it runs while the request waits. It never throws.
    final savedState = _readStateStorage.savedState();
    final feed = await _guard(() async {
      final response = await _apiClient.fetchNotices();
      return response.toDomain();
    });
    final saved = await savedState;

    return feed.copyWith(
      notices: [
        for (final notice in feed.notices)
          switch (_savedIsRead(saved, notice.id)) {
            final isRead? when isRead != notice.isRead => notice.copyWith(
              isRead: isRead,
            ),
            _ => notice,
          },
      ],
    );
  }

  /// What the phone saved for [id], or null if it saved nothing.
  static bool? _savedIsRead(SavedReadState saved, String id) {
    if (saved.unread.contains(id)) return false;
    if (saved.read.contains(id)) return true;
    return null;
  }

  @override
  Future<void> markRead(String id) async {
    await _guard(() => _apiClient.markRead(id));
    await _saveOnPhone(() => _readStateStorage.saveRead({id}));
  }

  @override
  Future<void> markUnread(String id) async {
    await _guard(() => _apiClient.markUnread(id));
    await _saveOnPhone(() => _readStateStorage.saveUnread({id}));
  }

  @override
  Future<void> markAllRead(Iterable<String> ids) async {
    await _guard(_apiClient.markAllRead);
    await _saveOnPhone(() => _readStateStorage.saveRead(ids));
  }

  /// The server already has the change, so a phone storage error must not
  /// fail the call: rolling back a confirmed save would show the wrong
  /// state. The next load still gets it from the server.
  Future<void> _saveOnPhone(Future<void> Function() save) async {
    try {
      await save();
    } catch (error) {
      if (kDebugMode) debugPrint('Could not save read state on device: $error');
    }
  }

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (error, stackTrace) {
      final failure = failureFromError(error);
      // The user only sees a friendly message, so keep the original error
      // for whoever debugs an unexpected one.
      if (kDebugMode && failure is UnknownFailure) {
        debugPrint(
          'Unexpected error from the notices API: $error\n$stackTrace',
        );
      }
      throw failure;
    }
  }
}

/// Maps any error from the network or parsing to a domain [Failure].
@visibleForTesting
Failure failureFromError(Object error) {
  return switch (error) {
    Failure() => error,
    DioException(type: DioExceptionType.badResponse, :final response) =>
      ServerFailure(response?.statusCode),
    DioException(
      type: DioExceptionType.connectionError ||
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout,
    ) =>
      const NetworkFailure(),
    _ => const UnknownFailure(),
  };
}
