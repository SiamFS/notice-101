import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Five placeholder rows shaped like notices, shown while loading with no
/// list to show: at launch, and after Retry.
///
/// Static rather than shimmering: the screen is meant to feel calm, and a
/// five-second shimmer is a lot of movement.
class NoticesSkeleton extends StatelessWidget {
  const NoticesSkeleton({super.key});

  static const rowCount = 5;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: context.tr('notices.loading'),
      child: ExcludeSemantics(
        child: ListView.separated(
          // A list only so a short screen clips instead of overflowing.
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(spacing.lg),
          itemCount: rowCount,
          separatorBuilder: (_, _) => SizedBox(height: spacing.lg),
          itemBuilder: (_, _) => const SkeletonRow(),
        ),
      ),
    );
  }
}

/// A square and two bars, the shape of a collapsed notice.
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final color = context.appColors.skeleton;
    final radius = BorderRadius.circular(spacing.radius);
    final barRadius = BorderRadius.circular(spacing.xs);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: spacing.tile,
          height: spacing.tile,
          decoration: BoxDecoration(color: color, borderRadius: radius),
        ),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: spacing.xs),
              Container(
                height: spacing.md,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: barRadius,
                ),
              ),
              SizedBox(height: spacing.sm),
              FractionallySizedBox(
                widthFactor: 0.45,
                child: Container(
                  height: spacing.md,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: barRadius,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
