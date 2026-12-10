import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/notice.dart';
import '../../domain/models/notice_category.dart';
import 'notices_view_model.dart';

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

  void select(NoticeFilter filter) => state = filter;
}

/// The notices the list shows under the selected filter, in feed order.
/// Null until the feed has loaded, so the screen can tell "nothing loaded
/// yet" from "nothing matches".
@riverpod
List<Notice>? visibleNotices(Ref ref) {
  final notices = ref.watch(
    noticesViewModelProvider.select((feed) => feed.value?.notices),
  );
  if (notices == null) return null;
  final filter = ref.watch(noticeFilterViewModelProvider);
  return [
    for (final notice in notices)
      if (filter.matches(notice)) notice,
  ];
}

/// Unread notices across the whole feed, whatever the filter. Computed
/// from the list rather than stored, so it can never disagree with it.
@riverpod
int unreadCount(Ref ref) {
  final notices = ref.watch(
    noticesViewModelProvider.select((feed) => feed.value?.notices),
  );
  return notices?.where((notice) => !notice.isRead).length ?? 0;
}
