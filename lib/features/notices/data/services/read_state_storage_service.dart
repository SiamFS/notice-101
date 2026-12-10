import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves which notices are read on the phone, so read state survives an app
/// restart.
///
/// Uses `SharedPreferencesAsync`, which the shared_preferences docs
/// recommend for new code over the legacy `SharedPreferences` API.
class ReadStateStorageService {
  ReadStateStorageService(this._prefs);

  static const key = 'read_notice_ids';

  final SharedPreferencesAsync _prefs;

  /// The last write, so the next one waits for it. Without this, two saves
  /// at once would both read the old set and the second would overwrite
  /// the first.
  Future<void> _lastWrite = Future.value();

  /// The saved read IDs. Never throws: if the stored data can't be read,
  /// the app carries on with the server's read state instead of failing.
  Future<Set<String>> readIds() async {
    try {
      return (await _prefs.getStringList(key))?.toSet() ?? {};
    } catch (error) {
      if (kDebugMode) debugPrint('Could not read saved read IDs: $error');
      return {};
    }
  }

  /// Adds [ids] to the saved set. Throws if the phone can't save.
  Future<void> addIds(Iterable<String> ids) {
    final toAdd = ids.toSet();
    final write = _lastWrite.then((_) => _add(toAdd));
    // A failed write must not block the ones queued after it.
    _lastWrite = write.catchError((Object _) {});
    return write;
  }

  Future<void> _add(Set<String> ids) async {
    final saved = await readIds();
    final updated = {...saved, ...ids};
    if (updated.length == saved.length) return;
    // Sorted so the stored value is stable and easy to inspect.
    await _prefs.setStringList(key, updated.toList()..sort());
  }
}
