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

/// Something for the screen to show once: a rolled-back save, or a swipe
/// that saved and can be undone.
///
/// No `==` on purpose: every event is a new object, so the same notice
/// failing twice still reaches the screen twice.
sealed class NoticeReadEvent {}

final class MarkReadFailed extends NoticeReadEvent {
  MarkReadFailed(this.id);

  final String id;
}

final class MarkUnreadFailed extends NoticeReadEvent {
  MarkUnreadFailed(this.id);

  final String id;
}

final class MarkAllReadFailed extends NoticeReadEvent {}

/// A swipe that the server confirmed. The screen offers Undo, which saves
/// the opposite.
final class SwipeSaved extends NoticeReadEvent {
  SwipeSaved(this.id, {required this.isRead});

  final String id;

  /// What the swipe changed the notice to.
  final bool isRead;
}

/// What this phone has marked read or unread, on top of what the server
/// says.
@freezed
abstract class NoticeReadState with _$NoticeReadState {
  const factory NoticeReadState({
    /// Notice id to read or unread, as marked here, saving or saved. A
    /// rollback puts back exactly what was here before.
    @Default(<String, bool>{}) Map<String, bool> overrides,

    /// Saves still waiting for the server.
    @Default(<String>{}) Set<String> pendingIds,

    /// The latest event for the screen.
    NoticeReadEvent? event,
  }) = _NoticeReadState;
}

/// Marks notices read or unread optimistically and rolls back a failed
/// save.
///
/// Kept apart from the feed and alive for the whole run, because pull to
/// refresh rebuilds the feed: a refresh during a save must neither undo the
/// optimistic change (the server may still say otherwise) nor stop the save
/// from rolling back if it fails.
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
    await _setOne(id, isRead: true);
  }

  /// Shows [id] unread at once and closes it, then saves. Does nothing if it
  /// is already unread or saving.
  Future<void> markUnread(String id) async {
    await _setOne(id, isRead: false);
  }

  /// Flips [id] between read and unread. Once the server confirms, the
  /// screen is told so it can offer Undo; Undo is a normal [markRead] or
  /// [markUnread], so it has its own rollback.
  ///
  /// Undo comes after the save rather than at once, so it never races the
  /// save it would undo.
  Future<void> swipe(String id) async {
    final notice = _notice(id);
    if (notice == null) return;
    final isRead = !notice.isRead;
    if (await _setOne(id, isRead: isRead) && ref.mounted) {
      state = state.copyWith(event: SwipeSaved(id, isRead: isRead));
    }
  }

  /// Returns whether a save ran and succeeded.
  Future<bool> _setOne(String id, {required bool isRead}) async {
    final notice = _notice(id);
    if (notice == null ||
        notice.isRead == isRead ||
        state.pendingIds.contains(id)) {
      return false;
    }
    final repository = ref.read(noticesRepositoryProvider);
    return _save(
      {id},
      isRead: isRead,
      isRead ? () => repository.markRead(id) : () => repository.markUnread(id),
      onFailure: isRead ? () => MarkReadFailed(id) : () => MarkUnreadFailed(id),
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
      isRead: true,
      () => ref.read(noticesRepositoryProvider).markAllRead([
        for (final notice in notices) notice.id,
      ]),
      onFailure: MarkAllReadFailed.new,
    );
  }

  Notice? _notice(String id) =>
      _displayed()?.where((notice) => notice.id == id).firstOrNull;

  /// What [displayedNotices] shows right now. Built here rather than read,
  /// because that provider watches this one.
  List<Notice>? _displayed() {
    final notices = ref.read(noticesViewModelProvider).value?.notices;
    return notices == null ? null : _withOverrides(notices, state.overrides);
  }

  /// Shows [ids] as [isRead], runs [save], and on failure puts back exactly
  /// what was marked for [ids] before, so anything else changed in the
  /// meantime stays. Safe because a notice has at most one save at a time.
  ///
  /// An unread notice reads as closed, so its card closes whenever a notice
  /// ends up unread: at once when marking unread, or on a failed read.
  Future<bool> _save(
    Set<String> ids,
    Future<void> Function() save, {
    required bool isRead,
    required NoticeReadEvent Function() onFailure,
  }) async {
    final before = {for (final id in ids) id: state.overrides[id]};
    state = state.copyWith(
      overrides: {...state.overrides, for (final id in ids) id: isRead},
      pendingIds: {...state.pendingIds, ...ids},
    );
    if (!isRead) _collapse(ids);
    try {
      await save();
      if (!ref.mounted) return false;
      state = state.copyWith(pendingIds: state.pendingIds.difference(ids));
      return true;
    } on Failure {
      if (!ref.mounted) return false;
      state = state.copyWith(
        overrides: {
          for (final MapEntry(:key, :value) in state.overrides.entries)
            if (!ids.contains(key)) key: value,
          for (final MapEntry(:key, :value) in before.entries) key: ?value,
        },
        pendingIds: state.pendingIds.difference(ids),
        event: onFailure(),
      );
      if (isRead) _collapse(ids);
      return false;
    }
  }

  void _collapse(Set<String> ids) =>
      ref.read(expandedNoticesViewModelProvider.notifier).collapse(ids);
}

/// The feed's notices with this phone's changes applied. Null until the
/// feed has loaded. The list, the filters and the badges all read this.
@riverpod
List<Notice>? displayedNotices(Ref ref) {
  final notices = ref.watch(
    noticesViewModelProvider.select((feed) => feed.value?.notices),
  );
  if (notices == null) return null;
  final overrides = ref.watch(
    noticeReadViewModelProvider.select((state) => state.overrides),
  );
  return _withOverrides(notices, overrides);
}

/// Unchanged notices keep the same object, so their cards can tell nothing
/// changed.
List<Notice> _withOverrides(
  List<Notice> notices,
  Map<String, bool> overrides,
) => [
  for (final notice in notices)
    switch (overrides[notice.id]) {
      final isRead? when isRead != notice.isRead => notice.copyWith(
        isRead: isRead,
      ),
      _ => notice,
    },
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
