import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.g.dart';

/// Whether the hidden debug menu can be opened: always in debug builds, and
/// in a release build only when it is made with
/// `--dart-define=DEBUG_MENU=true`. The downloadable APK is, so reviewers
/// can show a failed load or save without building the app.
const kDebugMenuEnabled = kDebugMode || bool.fromEnvironment('DEBUG_MENU');

/// Makes the next load or save fail once, so the error state and the
/// rollback can be shown on demand.
///
/// The mock API reads these; the debug menu ([kDebugMenuEnabled]) sets them.
class DebugSwitches {
  bool failNextLoad = false;
  bool failNextSave = false;

  /// Returns whether this load should fail, and turns the switch off so
  /// only one load fails.
  bool takeFailNextLoad() {
    final fail = failNextLoad;
    failNextLoad = false;
    return fail;
  }

  /// Returns whether this save should fail, and turns the switch off so
  /// only one save fails.
  bool takeFailNextSave() {
    final fail = failNextSave;
    failNextSave = false;
    return fail;
  }
}

/// One shared instance for the whole app run, so the switch the UI sets is
/// the one the mock API reads.
@Riverpod(keepAlive: true)
DebugSwitches debugSwitches(Ref ref) => DebugSwitches();
