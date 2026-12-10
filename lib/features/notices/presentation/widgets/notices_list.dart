import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../view_models/notice_filter_view_model.dart';
import '../view_models/notice_read_view_model.dart';
import '../view_models/notices_view_model.dart';
import 'caught_up_view.dart';
import 'empty_view.dart';
import 'filter_chips_bar.dart';
import 'full_height_scroll_view.dart';
import 'notice_card.dart';
import 'swipe_background.dart';

/// The loaded screen: chips, then the notices that match them.
///
/// One scroll view holds everything, so pull to refresh works whether it
/// shows cards or one of the empty messages.
class NoticesList extends ConsumerWidget {
  const NoticesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only the loaded feed matters here, not loading flags, so a refresh
    // doesn't rebuild the list.
    final feed = ref.watch(noticesViewModelProvider.select((s) => s.value));
    final notices = ref.watch(visibleNoticesProvider);
    final filter = ref.watch(noticeFilterViewModelProvider);
    final spacing = context.spacing;

    // Only built once a feed has loaded.
    if (feed == null || notices == null) return const SizedBox.shrink();

    // With no notices at all, chips would only filter nothing, so the
    // empty view stands alone.
    if (feed.notices.isEmpty) {
      return const FullHeightScrollView(child: EmptyView());
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            spacing.lg,
            spacing.sm,
            spacing.lg,
            spacing.md,
          ),
          sliver: const SliverToBoxAdapter(child: FilterChipsBar()),
        ),
        if (notices.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: filter is UnreadFilter
                ? const CaughtUpView()
                : const EmptyView(),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
            sliver: SliverList.separated(
              itemCount: notices.length,
              separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
              itemBuilder: (context, index) {
                final notice = notices[index];
                return Dismissible(
                  key: ValueKey(notice.id),
                  background: SwipeBackground(
                    isRead: notice.isRead,
                    alignment: AlignmentDirectional.centerStart,
                  ),
                  secondaryBackground: SwipeBackground(
                    isRead: notice.isRead,
                    alignment: AlignmentDirectional.centerEnd,
                  ),
                  // A swipe either way flips read and unread. The card
                  // springs back: it never leaves the list by being swiped.
                  confirmDismiss: (_) async {
                    unawaited(
                      ref
                          .read(noticeReadViewModelProvider.notifier)
                          .swipe(notice.id),
                    );
                    return false;
                  },
                  child: NoticeCard(
                    notice: notice,
                    serverTime: feed.serverTime,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
