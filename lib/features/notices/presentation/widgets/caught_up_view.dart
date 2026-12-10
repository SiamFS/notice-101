import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'state_message.dart';

/// Shown under the Unread filter once every notice has been read.
class CaughtUpView extends StatelessWidget {
  const CaughtUpView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return StateMessage(
      icon: Icons.done_all,
      iconColor: colorScheme.primary,
      circleColor: colorScheme.primaryContainer,
      title: context.tr('caughtUp.title'),
      message: context.tr('caughtUp.message'),
    );
  }
}
