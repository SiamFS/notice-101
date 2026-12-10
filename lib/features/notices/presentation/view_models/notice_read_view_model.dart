import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/failures.dart';
import '../../domain/models/notice.dart';
import '../../domain/repositories/notices_repository.dart';
import 'expanded_notices_view_model.dart';
import 'notices_view_model.dart';

part 'notice_read_view_model.freezed.dart';
part 'notice_read_view_model.g.dart';

/// A save that failed and was rolled back, for the screen to show once.
///
/// No `==` on purpose: every failure is a new object, so the same notice
/// failing twice still reaches the screen twice.
sealed class ReadSaveFailure {}

final class MarkReadFailed extends ReadSaveFailure {
  MarkReadFailed(this.id);

  final String id;
}

final class MarkAllReadFailed extends ReadSaveFailure {}

/// What this phone has marked read, on top of what the server says.
@freezed
abstract class NoticeReadState with _$NoticeReadState {
  const factory NoticeReadState({
    /// Marked read here, saving or saved. Removed only by a rollback.
    @Default(<String>{}) Set<String> readIds,

    /// Saves still waiting for the server.
    @Default(<String>{}) Set<String> pendingIds,

    /// The latest rolled-back save.
    ReadSaveFailure? failure,
  }) = _NoticeReadState;
}

/// Marks notices read optimistically and rolls back a failed save.
///
/// Kept apart from the feed and alive for the whole run, because pull to
/// refresh rebuilds the feed: a refresh during a save must neither undo the
/// optimistic read (the server may still say unread) nor stop the save from
/// rolling back if it fails.
@Riverpod(keepAlive: true)
class NoticeReadViewModel extends _$NoticeReadViewModel {
  @override
  NoticeReadState build() => const NoticeReadState();

  /// Opens or closes a notice in place. Opening it marks it read.
  void openOrClose(String id) {
    final opening = !ref.read(expandedNoticesViewModelProvider).contains(id);
    ref.read(expandedNoticesViewModelProvider.notifier).toggle(id);
    // The card doesn't wait: the notice shows read before the save ends.
    if (opening) unawaited(markRead(id));
  }

  /// Shows [id] read at once, then saves it. Does nothing if it is already
  /// read or saving, so a double tap sends one request.
  Future<void> markRead(String id) async {
    final notice = _displayed()?.where((notice) => notice.id == id).firstOrNull;
    if (notice == null || notice.isRead || state.pendingIds.contains(id)) {
      return;
    }
    await _save(
      {id},
      () => ref.read(noticesRepositoryProvider).markRead(id),
      onFailure: () => MarkReadFailed(id),
    );
  }

  /// Shows every notice read at once, then saves. Does nothing while any
  /// save is in flight, so a failure can only undo its own changes.
  Future<void> markAllRead() async {
    final notices = _displayed();
    if (notices == null || !_canMarkAllRead(notices, state)) return;
    final unreadIds = {
      for (final notice in notices)
        if (!notice.isRead) notice.id,
    };
    await _save(
      unreadIds,
      () => ref.read(noticesRepositoryProvider).markAllRead([
        for (final notice in notices) notice.id,
      ]),
      onFailure: MarkAllReadFailed.new,
    );
  }

  /// What [displayedNotices] shows right now. Built here rather than read,
  /// because that provider watches this one.
  List<Notice>? _displayed() {
    final notices = ref.read(noticesViewModelProvider).value?.notices;
    return notices == null ? null : _withReads(notices, state.readIds);
  }

  /// Marks [ids] read, runs [save], and on failure restores exactly [ids],
  /// so anything else read in the meantime stays read.
  Future<void> _save(
    Set<String> ids,
    Future<void> Function() save, {
    required ReadSaveFailure Function() onFailure,
  }) async {
    state = state.copyWith(
      readIds: {...state.readIds, ...ids},
      pendingIds: {...state.pendingIds, ...ids},
    );
    try {
      await save();
      if (!ref.mounted) return;
      state = state.copyWith(pendingIds: state.pendingIds.difference(ids));
    } on Failure {
      if (!ref.mounted) return;
      state = state.copyWith(
        readIds: state.readIds.difference(ids),
        pendingIds: state.pendingIds.difference(ids),
        failure: onFailure(),
      );
      // An unread notice reads as closed, as it was before the tap.
      ref.read(expandedNoticesViewModelProvider.notifier).collapse(ids);
    }
  }
}

/// The feed's notices with this phone's reads applied. Null until the feed
/// has loaded. The list, the filters and the badges all read this.
@riverpod
List<Notice>? displayedNotices(Ref ref) {
  final notices = ref.watch(
    noticesViewModelProvider.select((feed) => feed.value?.notices),
  );
  if (notices == null) return null;
  final readIds = ref.watch(
    noticeReadViewModelProvider.select((state) => state.readIds),
  );
  return _withReads(notices, readIds);
}

/// Unchanged notices keep the same object, so their cards can tell nothing
/// changed.
List<Notice> _withReads(List<Notice> notices, Set<String> readIds) => [
  for (final notice in notices)
    notice.isRead || !readIds.contains(notice.id)
        ? notice
        : notice.copyWith(isRead: true),
];

/// Whether "Mark all read" can run: something is unread and no save is in
/// flight.
@riverpod
bool canMarkAllRead(Ref ref) {
  final notices = ref.watch(displayedNoticesProvider);
  final state = ref.watch(noticeReadViewModelProvider);
  return notices != null && _canMarkAllRead(notices, state);
}

bool _canMarkAllRead(List<Notice> notices, NoticeReadState state) =>
    state.pendingIds.isEmpty && notices.any((notice) => !notice.isRead);
