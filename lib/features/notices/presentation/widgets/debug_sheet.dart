import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/debug/debug_switches.dart';

/// Shows the debug switches, so the error state and a failed save can be
/// shown on demand. The screen opens this only when
/// [kDebugMenuEnabled].
Future<void> showDebugSheet(BuildContext context, DebugSwitches switches) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => _DebugSheet(switches: switches),
  );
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
          SwitchListTile(
            title: Text(context.tr('debug.failNextSave')),
            value: switches.failNextSave,
            onChanged: (value) => setState(() => switches.failNextSave = value),
          ),
        ],
      ),
    );
  }
}
