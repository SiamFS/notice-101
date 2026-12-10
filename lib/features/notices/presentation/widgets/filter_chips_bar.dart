import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/notice_category.dart';
import '../view_models/notice_filter_view_model.dart';
import 'notice_category_labels.dart';
import 'unread_badge.dart';

/// The order the wireframe draws, not the enum's declaration order.
const _categoryOrder = [
  NoticeCategory.exams,
  NoticeCategory.classes,
  NoticeCategory.general,
];

/// All, Unread (with its count), then one chip per category. Wraps onto a
/// second line instead of scrolling sideways, so every chip stays visible
/// even with large text.
class FilterChipsBar extends ConsumerWidget {
  const FilterChipsBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(noticeFilterViewModelProvider);
    final unreadCount = ref.watch(unreadCountProvider);
    final spacing = context.spacing;

    Widget chip(NoticeFilter filter, Widget label) => ChoiceChip(
      label: label,
      selected: selected == filter,
      onSelected: (_) =>
          ref.read(noticeFilterViewModelProvider.notifier).select(filter),
    );

    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.sm,
      children: [
        chip(const AllFilter(), Text(context.tr('filters.all'))),
        chip(
          const UnreadFilter(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.tr('filters.unread')),
              if (unreadCount > 0) ...[
                SizedBox(width: spacing.xs),
                UnreadBadge(
                  count: unreadCount,
                  onPrimary: selected == const UnreadFilter(),
                ),
              ],
            ],
          ),
        ),
        for (final category in _categoryOrder)
          chip(
            CategoryFilter(category),
            Text(categoryLabel(context, category)),
          ),
      ],
    );
  }
}
