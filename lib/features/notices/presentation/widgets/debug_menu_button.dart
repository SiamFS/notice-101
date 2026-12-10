import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/debug/debug_switches.dart';

/// Opens the debug switches, so the error state can be shown on demand.
/// The screen adds this only in debug builds.
class DebugMenuButton extends ConsumerWidget {
  const DebugMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: context.tr('debug.tooltip'),
      icon: const Icon(Icons.bug_report_outlined),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        builder: (_) => _DebugSheet(switches: ref.read(debugSwitchesProvider)),
      ),
    );
  }
}

class _DebugSheet extends StatefulWidget {
  const _DebugSheet({required this.switches});

  final DebugSwitches switches;

  @override
  State<_DebugSheet> createState() => _DebugSheetState();
}

// DebugSwitches is plain mutable config the mock API reads on its next
// request, not state anything watches, so the sheet redraws itself.
class _DebugSheetState extends State<_DebugSheet> {
  @override
  Widget build(BuildContext context) {
    final switches = widget.switches;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              context.tr('debug.title'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          SwitchListTile(
            title: Text(context.tr('debug.failNextLoad')),
            value: switches.failNextLoad,
            onChanged: (value) => setState(() => switches.failNextLoad = value),
          ),
        ],
      ),
    );
  }
}
