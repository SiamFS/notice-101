import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/links/link_launcher.dart';

/// The attached file of a notice. Tapping it opens [link] in the phone's
/// browser or PDF viewer; it doesn't open the notice or mark it read.
class AttachmentChip extends ConsumerWidget {
  const AttachmentChip({super.key, required this.link, required this.name});

  final Uri link;

  /// The file name shown on the chip.
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ActionChip(
      avatar: const Icon(Icons.attach_file),
      label: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      tooltip: context.tr('attachment.open'),
      onPressed: () => _open(context, ref),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final message = context.tr('attachment.openFailed');
    final opened = await ref.read(linkLauncherProvider)(link);
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
