import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/notice.dart';
import '../../domain/relative_time.dart';
import '../view_models/expanded_notices_view_model.dart';
import '../view_models/notice_read_view_model.dart';
import 'attachment_chip.dart';
import 'notice_category_labels.dart';
import 'relative_time_text.dart';

/// How far a read notice fades back: clearly quieter than unread, while
/// its smaller grey meta text stays readable. A ratio, not a colour, so it
/// lives here rather than in the theme.
const _readOpacity = 0.7;

const _animationDuration = Duration(milliseconds: 200);

/// One notice in the list. Tapping it opens the full text in place and
/// marks it read.
///
/// Unread is shown three ways, so it never depends on colour alone: a bold
/// title, a "New" label and full opacity. Screen readers hear "Unread".
class NoticeCard extends ConsumerWidget {
  const NoticeCard({super.key, required this.notice, required this.serverTime});

  final Notice notice;

  /// Ages are measured against the server's clock, not the phone's.
  final DateTime serverTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expanded = ref.watch(isNoticeExpandedProvider(notice.id));
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final languageCode = context.locale.languageCode;
    final unread = !notice.isRead;

    final time = relativeTimeText(
      context,
      RelativeTime.between(published: notice.publishedAt, now: serverTime),
    );
    final meta = '$time · ${categoryLabel(context, notice.category)}';

    final link = notice.link;
    final attachmentName = notice.attachmentName;

    return AnimatedOpacity(
      // An open notice stays fully visible so its text is easy to read.
      opacity: notice.isRead && !expanded ? _readOpacity : 1,
      duration: _animationDuration,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The notice is one node for screen readers. The attachment
            // stays outside it, so it remains a button of its own.
            MergeSemantics(
              child: Semantics(
                button: true,
                expanded: expanded,
                label: unread ? context.tr('notice.unread') : null,
                onTapHint: context.tr(
                  expanded ? 'notice.collapseHint' : 'notice.expandHint',
                ),
                // The swipe, for anyone who can't swipe.
                customSemanticsActions: {
                  CustomSemanticsAction(
                    label: context.tr(
                      unread ? 'notice.markRead' : 'notice.markUnread',
                    ),
                  ): () => unawaited(
                    ref
                        .read(noticeReadViewModelProvider.notifier)
                        .swipe(notice.id),
                  ),
                },
                child: InkWell(
                  onTap: () => ref
                      .read(noticeReadViewModelProvider.notifier)
                      .openOrClose(notice.id),
                  child: Padding(
                    padding: EdgeInsets.all(spacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CategoryTile(icon: categoryIcon(notice.category)),
                        SizedBox(width: spacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notice.title(languageCode),
                                maxLines: expanded ? null : 2,
                                overflow: expanded
                                    ? null
                                    : TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: unread
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                              SizedBox(height: spacing.xs),
                              Text(
                                meta,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              AnimatedSize(
                                duration: _animationDuration,
                                alignment: Alignment.topCenter,
                                child: expanded
                                    ? Padding(
                                        padding: EdgeInsets.only(
                                          top: spacing.sm,
                                        ),
                                        child: Text(
                                          notice.body(languageCode),
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      )
                                    : const SizedBox(width: double.infinity),
                              ),
                            ],
                          ),
                        ),
                        if (unread) ...[
                          SizedBox(width: spacing.sm),
                          // The "Unread" semantics label already says this.
                          ExcludeSemantics(
                            child: Text(
                              context.tr('notice.new'),
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: context.appColors.newLabel,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (link != null && attachmentName != null)
              Padding(
                // Lines the chip up with the title, under the icon's column.
                padding: EdgeInsetsDirectional.only(
                  start: spacing.md + spacing.tile + spacing.md,
                  end: spacing.md,
                  bottom: spacing.md,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AttachmentChip(
                    noticeId: notice.id,
                    link: link,
                    name: attachmentName,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;
    return Container(
      width: spacing.tile,
      height: spacing.tile,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(spacing.radius),
      ),
      child: Icon(icon, color: colorScheme.onPrimaryContainer),
    );
  }
}
