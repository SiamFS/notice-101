import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/debug/debug_switches.dart';
import '../../../../core/l10n/app_locales.dart';
import '../view_models/notice_read_view_model.dart';
import '../view_models/notices_view_model.dart';
import 'debug_sheet.dart';
import 'error_view.dart';
import 'full_height_scroll_view.dart';
import 'locale_fade_in.dart';
import 'notices_list.dart';
import 'notices_skeleton.dart';

/// The app bar's own cap on its title's text size (Material's 1.34).
const _maxActionsTextScale = 1.34;

/// The app's single screen.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(noticesViewModelProvider);

    ref.listen(noticeReadViewModelProvider.select((state) => state.event), (
      _,
      event,
    ) {
      if (event != null) _showReadEvent(context, ref, event);
    });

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

    return LocaleFadeIn(
      child: Scaffold(
        appBar: AppBar(
          title: const _Title(),
          actions: [
            const _LanguageButton(),
            // Like the chips, only for a list the student can see. Its text
            // grows only as far as the app bar lets its title grow; past that
            // it can't fit beside the title on a small phone.
            if (showsList)
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: _maxActionsTextScale,
                child: const _MarkAllReadButton(),
              ),
          ],
        ),
        body: body,
      ),
    );
  }
}

/// How long a read-state snackbar stays: longer than the default 4 s, so
/// there is time to reach its action.
const _readEventDuration = Duration(seconds: 6);

/// Tells the student a save was rolled back, with a Retry that runs the
/// same save again, or that a swipe was saved, with an Undo that saves the
/// opposite. Replaces any snackbar already showing, so they don't queue up.
///
/// It closes by itself, unlike Material's default for a snackbar with an
/// action: left open it would go stale once the notice changes another way.
/// With a screen reader on it stays until dismissed, so it can be reached.
void _showReadEvent(
  BuildContext context,
  WidgetRef ref,
  NoticeReadEvent event,
) {
  final readViewModel = ref.read(noticeReadViewModelProvider.notifier);
  final (
    String messageKey,
    String actionKey,
    Future<void> Function() action,
  ) = switch (event) {
    MarkReadFailed(:final id) => (
      'saveFailed.one',
      'saveFailed.retry',
      () => readViewModel.markRead(id),
    ),
    MarkUnreadFailed(:final id) => (
      'saveFailed.unread',
      'saveFailed.retry',
      () => readViewModel.markUnread(id),
    ),
    MarkAllReadFailed() => (
      'saveFailed.all',
      'saveFailed.retry',
      readViewModel.markAllRead,
    ),
    SwipeSaved(:final id, isRead: true) => (
      'swiped.read',
      'swiped.undo',
      () => readViewModel.markUnread(id),
    ),
    SwipeSaved(:final id, isRead: false) => (
      'swiped.unread',
      'swiped.undo',
      () => readViewModel.markRead(id),
    ),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(context.tr(messageKey)),
        duration: _readEventDuration,
        persist: MediaQuery.accessibleNavigationOf(context),
        action: SnackBarAction(
          label: context.tr(actionKey),
          onPressed: () => unawaited(action()),
        ),
      ),
    );
}

class _MarkAllReadButton extends ConsumerWidget {
  const _MarkAllReadButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Off with nothing unread, and while any save is in flight.
    final enabled = ref.watch(canMarkAllReadProvider);
    return TextButton(
      onPressed: enabled
          ? () => unawaited(
              ref.read(noticeReadViewModelProvider.notifier).markAllRead(),
            )
          : null,
      child: Text(context.tr('notices.markAllRead')),
    );
  }
}

/// "Notices". The unread count lives on the Unread chip only, next to the
/// filter it counts.
class _Title extends ConsumerWidget {
  const _Title();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Shrinks rather than cutting the title off when the actions leave
    // little room: a small phone with large text, or Bangla.
    final title = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(context.tr('notices.title')),
    );
    if (!kDebugMode) return title;
    // A hidden way in, so nothing debug-only shows on screen or in
    // screenshots.
    return GestureDetector(
      onLongPress: () =>
          showDebugSheet(context, ref.read(debugSwitchesProvider)),
      child: title,
    );
  }
}

/// Matches the screen's fade when the language changes.
const _labelSwitchDuration = Duration(milliseconds: 200);

/// Shows the language a tap switches to, written in that language ("বাং"
/// or "EN"), so its job is clear without the tooltip. Short enough to
/// leave room for "Mark all read".
class _LanguageButton extends StatelessWidget {
  const _LanguageButton();

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale == AppLocales.bangla;
    final label = context.tr('language.switchLabel');
    return IconButton(
      tooltip: context.tr('language.tooltip'),
      // The tooltip already reads the full phrase to screen readers.
      icon: ExcludeSemantics(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _maxActionsTextScale,
          // Only this small label animates; the screen has its own fade.
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : _labelSwitchDuration,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: 0.8, end: 1.0).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              label,
              key: ValueKey(label),
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
      onPressed: () =>
          context.setLocale(isBangla ? AppLocales.english : AppLocales.bangla),
    );
  }
}
