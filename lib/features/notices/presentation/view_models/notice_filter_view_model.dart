import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/notice.dart';
import '../../domain/models/notice_category.dart';
import 'expanded_notices_view_model.dart';
import 'notice_read_view_model.dart';

part 'notice_filter_view_model.g.dart';

/// Which notices the chips at the top let through.
sealed class NoticeFilter {
  const NoticeFilter();

  bool matches(Notice notice);
}

final class AllFilter extends NoticeFilter {
  const AllFilter();

  @override
  bool matches(Notice notice) => true;

  @override
  bool operator ==(Object other) => other is AllFilter;

  @override
  int get hashCode => (AllFilter).hashCode;
}

final class UnreadFilter extends NoticeFilter {
  const UnreadFilter();

  @override
  bool matches(Notice notice) => !notice.isRead;

  @override
  bool operator ==(Object other) => other is UnreadFilter;

  @override
  int get hashCode => (UnreadFilter).hashCode;
}

final class CategoryFilter extends NoticeFilter {
  const CategoryFilter(this.category);

  final NoticeCategory category;

  @override
  bool matches(Notice notice) => notice.category == category;

  @override
  bool operator ==(Object other) =>
      other is CategoryFilter && other.category == category;

  @override
  int get hashCode => Object.hash(CategoryFilter, category);
}

/// The selected chip. Filtering happens on the loaded list, so switching
/// chips is instant and sends no request.
///
/// Kept alive so the choice survives moments when no chip is on screen,
/// such as a retry after an error.
@Riverpod(keepAlive: true)
class NoticeFilterViewModel extends _$NoticeFilterViewModel {
  @override
  NoticeFilter build() => const AllFilter();

  void select(NoticeFilter filter) {
    // Opening a card marks it read, so a card opened under another filter
    // doesn't belong under Unread. Closing them means the open cards there
    // are only ones opened there.
    if (filter is UnreadFilter && state is! UnreadFilter) {
      ref.read(expandedNoticesViewModelProvider.notifier).collapseAll();
    }
    state = filter;
  }
}

/// The notices the list shows under the selected filter, in feed order.
/// Null until the feed has loaded, so the screen can tell "nothing loaded
/// yet" from "nothing matches".
///
/// Under Unread a notice opened there stays listed after it becomes read,
/// so it doesn't vanish while the student is reading it. It leaves once
/// closed.
@riverpod
List<Notice>? visibleNotices(Ref ref) {
  final notices = ref.watch(displayedNoticesProvider);
  if (notices == null) return null;
  final filter = ref.watch(noticeFilterViewModelProvider);
  final expanded = filter is UnreadFilter
      ? ref.watch(expandedNoticesViewModelProvider)
      : const <String>{};
  return [
    for (final notice in notices)
      if (filter.matches(notice) || expanded.contains(notice.id)) notice,
  ];
}

/// Unread notices across the whole feed, whatever the filter. Computed
/// from the list rather than stored, so it can never disagree with it.
@riverpod
int unreadCount(Ref ref) {
  final notices = ref.watch(displayedNoticesProvider);
  return notices?.where((notice) => !notice.isRead).length ?? 0;
}
