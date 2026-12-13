import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/links/link_launcher.dart';
import '../view_models/notice_read_view_model.dart';

/// The attached file of a notice. Tapping it opens [link] over the app and
/// marks the notice read, because the student has seen what it is about. The
/// card stays as it was.
class AttachmentChip extends ConsumerWidget {
  const AttachmentChip({
    super.key,
    required this.noticeId,
    required this.link,
    required this.name,
  });

  final String noticeId;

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
    // Read before the wait: the card may have left the list by the time the
    // link opens, and the notice should still be marked read.
    final noticeRead = ref.read(noticeReadViewModelProvider.notifier);
    final opened = await ref.read(linkLauncherProvider)(link);
    if (opened) {
      unawaited(noticeRead.markRead(noticeId));
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
