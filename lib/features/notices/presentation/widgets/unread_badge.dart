import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/localized_number.dart';
import '../../../../core/theme/app_spacing.dart';

/// A small pill with the number of unread notices. Hidden at zero.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count, this.onPrimary = false});

  final int count;

  /// Swaps the colours for use on a primary-coloured background, such as
  /// the selected Unread chip, where a primary pill would disappear.
  final bool onPrimary;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;
    final number = localizedNumber(count, context.locale.languageCode);

    return Semantics(
      label: context.tr('badge.unread', namedArgs: {'count': number}),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: onPrimary ? colorScheme.onPrimary : colorScheme.primary,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.sm),
          child: Text(
            number,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: onPrimary ? colorScheme.primary : colorScheme.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
