import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the phone has saved: notices marked read and notices marked unread.
/// An id is in at most one of the two sets.
typedef SavedReadState = ({Set<String> read, Set<String> unread});

/// Saves which notices were marked read or unread on the phone, so that
/// state survives an app restart.
///
/// Unread is saved too, not only read: a notice the server already has as
/// read and that was swiped back to unread would otherwise come back read.
///
/// Uses `SharedPreferencesAsync`, which the shared_preferences docs
/// recommend for new code over the legacy `SharedPreferences` API.
class ReadStateStorageService {
  ReadStateStorageService(this._prefs);

  static const readKey = 'read_notice_ids';
  static const unreadKey = 'unread_notice_ids';

  final SharedPreferencesAsync _prefs;

  /// The last write, so the next one waits for it. Without this, two saves
  /// at once would both read the old sets and the second would overwrite
  /// the first.
  Future<void> _lastWrite = Future.value();

  /// Both saved sets. Never throws: a set that can't be read counts as
  /// empty, and the app carries on with the server's read state.
  Future<SavedReadState> savedState() async =>
      (read: await _ids(readKey), unread: await _ids(unreadKey));

  /// Saves [ids] as read. Throws if the phone can't save.
  Future<void> saveRead(Iterable<String> ids) =>
      _queue(ids, into: readKey, outOf: unreadKey);

  /// Saves [ids] as unread. Throws if the phone can't save.
  Future<void> saveUnread(Iterable<String> ids) =>
      _queue(ids, into: unreadKey, outOf: readKey);

  Future<void> _queue(
    Iterable<String> ids, {
    required String into,
    required String outOf,
  }) {
    final moving = ids.toSet();
    final write = _lastWrite.then((_) => _move(moving, into, outOf));
    // A failed write must not block the ones queued after it.
    _lastWrite = write.catchError((Object _) {});
    return write;
  }

  /// Takes [ids] out of one set first, then adds them to the other. If the
  /// second write fails, the ids are in neither set and the server's answer
  /// decides, rather than both sets claiming opposite things.
  Future<void> _move(Set<String> ids, String into, String outOf) async {
    final from = await _ids(outOf);
    if (from.intersection(ids).isNotEmpty) {
      await _write(outOf, from.difference(ids));
    }
    final to = await _ids(into);
    if (!to.containsAll(ids)) await _write(into, {...to, ...ids});
  }

  Future<Set<String>> _ids(String key) async {
    try {
      return (await _prefs.getStringList(key))?.toSet() ?? {};
    } catch (error) {
      if (kDebugMode) debugPrint('Could not read saved $key: $error');
      return {};
    }
  }

  /// Sorted so the stored value is stable and easy to inspect.
  Future<void> _write(String key, Set<String> ids) =>
      _prefs.setStringList(key, ids.toList()..sort());
}
