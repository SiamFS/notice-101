import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import 'state_message.dart';

/// Shown whenever the latest load failed, including a pull to refresh
/// over an older list. Whatever went wrong, the student sees the same kind
/// message and a way to try again.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return StateMessage(
      icon: Icons.warning_amber_rounded,
      iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
      circleColor: context.appColors.dangerContainer,
      title: context.tr('error.title'),
      message: context.tr('error.message'),
      action: FilledButton(
        onPressed: onRetry,
        child: Text(context.tr('error.retry')),
      ),
    );
  }
}
