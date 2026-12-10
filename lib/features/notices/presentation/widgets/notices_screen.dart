import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_locales.dart';
import '../../../../core/theme/app_spacing.dart';
import '../view_models/notice_filter_view_model.dart';
import '../view_models/notices_view_model.dart';
import 'debug_menu_button.dart';
import 'error_view.dart';
import 'full_height_scroll_view.dart';
import 'notices_list.dart';
import 'notices_skeleton.dart';
import 'unread_badge.dart';

/// The app's single screen.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(noticesViewModelProvider);

    Future<void> refresh() =>
        ref.read(noticesViewModelProvider.notifier).refresh();

    // The order of these cases is the behaviour:
    // - a failed load shows the error view, even if an older list exists,
    //   so going offline always ends in the same state with Retry;
    // - loading after an error (Retry) shows the skeleton, not the old error;
    // - otherwise any loaded list stays on screen while it refreshes.
    final (Widget body, bool showsList) = switch (feed) {
      AsyncValue(hasError: true, isLoading: false) => (
        RefreshIndicator(
          onRefresh: refresh,
          child: FullHeightScrollView(
            child: ErrorView(
              onRetry: () => ref.invalidate(noticesViewModelProvider),
            ),
          ),
        ),
        false,
      ),
      AsyncValue(hasError: false, hasValue: true) => (
        RefreshIndicator(onRefresh: refresh, child: const NoticesList()),
        true,
      ),
      _ => (const NoticesSkeleton(), false),
    };

    return Scaffold(
      appBar: AppBar(
        title: _Title(showUnreadCount: showsList),
        actions: [
          if (kDebugMode) const DebugMenuButton(),
          const _LanguageButton(),
        ],
      ),
      body: body,
    );
  }
}

/// "Notices" and, while the list is shown, the unread count beside it.
class _Title extends ConsumerWidget {
  const _Title({required this.showUnreadCount});

  /// Off during loading and errors, when the count would describe notices
  /// the student can't see.
  final bool showUnreadCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = showUnreadCount ? ref.watch(unreadCountProvider) : 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            context.tr('notices.title'),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (unreadCount > 0) ...[
          SizedBox(width: context.spacing.sm),
          UnreadBadge(count: unreadCount),
        ],
      ],
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton();

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale == AppLocales.bangla;
    return Tooltip(
      message: context.tr('language.tooltip'),
      child: TextButton(
        onPressed: () => context.setLocale(
          isBangla ? AppLocales.english : AppLocales.bangla,
        ),
        child: Text(context.tr('language.switchTo')),
      ),
    );
  }
}
