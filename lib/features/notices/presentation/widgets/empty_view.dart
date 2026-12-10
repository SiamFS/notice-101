import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'state_message.dart';

/// Shown when the school has sent no notices, or none in a category.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return StateMessage(
      icon: Icons.campaign_outlined,
      iconColor: colorScheme.primary,
      circleColor: colorScheme.primaryContainer,
      title: context.tr('empty.title'),
      message: context.tr('empty.message'),
    );
  }
}
