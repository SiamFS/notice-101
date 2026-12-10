import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';

/// What shows under a notice while it is swiped: what letting go will do.
/// [alignment] puts the icon and label on the side the card moves away from.
class SwipeBackground extends StatelessWidget {
  const SwipeBackground({
    super.key,
    required this.isRead,
    required this.alignment,
  });

  /// Whether the notice is read now, so the swipe will mark it unread.
  final bool isRead;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(spacing.radius),
      ),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.lg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isRead
                    ? Icons.mark_email_unread_outlined
                    : Icons.mark_email_read_outlined,
                color: colorScheme.onPrimaryContainer,
              ),
              SizedBox(width: spacing.sm),
              Text(
                context.tr(isRead ? 'notice.markUnread' : 'notice.markRead'),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
