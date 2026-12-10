import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/services/read_state_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  void useStore(Map<String, Object> data) {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(data);
  }

  ReadStateStorageService build() =>
      ReadStateStorageService(SharedPreferencesAsync());

  Future<List<String>?> stored(String key) =>
      SharedPreferencesAsync().getStringList(key);

  test('nothing saved yet gives two empty sets', () async {
    useStore({});
    final saved = await build().savedState();
    expect(saved.read, isEmpty);
    expect(saved.unread, isEmpty);
  });

  test('read ids are added to and read back', () async {
    useStore({});
    final source = build();

    await source.saveRead({'n_001'});
    await source.saveRead({'n_003', 'n_001'});

    expect((await source.savedState()).read, {'n_001', 'n_003'});
  });

  test('saved ids survive a new instance (an app restart)', () async {
    useStore({});
    await build().saveRead({'n_001'});
    await build().saveUnread({'n_002'});

    final saved = await build().savedState();
    expect(saved.read, {'n_001'});
    expect(saved.unread, {'n_002'});
  });

  test('uses the read_notice_ids and unread_notice_ids keys', () async {
    useStore({});
    await build().saveRead({'n_002'});
    await build().saveUnread({'n_004'});

    expect(await stored(ReadStateStorageService.readKey), ['n_002']);
    expect(await stored(ReadStateStorageService.unreadKey), ['n_004']);
  });

  test('saving unread moves an id out of the read set', () async {
    useStore({});
    final source = build();
    await source.saveRead({'n_001', 'n_002'});

    await source.saveUnread({'n_001'});

    final saved = await source.savedState();
    expect(saved.read, {'n_002'});
    expect(saved.unread, {'n_001'});
  });

  test('saving read moves ids out of the unread set', () async {
    useStore({});
    final source = build();
    await source.saveUnread({'n_001', 'n_002'});

    await source.saveRead({'n_001', 'n_003'});

    final saved = await source.savedState();
    expect(saved.read, {'n_001', 'n_003'});
    expect(saved.unread, {'n_002'});
  });

  test('an install that only has read ids keeps them', () async {
    useStore({
      ReadStateStorageService.readKey: ['n_001'],
    });
    final saved = await build().savedState();
    expect(saved.read, {'n_001'});
    expect(saved.unread, isEmpty);
  });

  test('saves at once all survive (no lost update)', () async {
    useStore({});
    final source = build();

    await Future.wait([
      source.saveRead({'n_001'}),
      source.saveUnread({'n_003'}),
      source.saveRead({'n_006', 'n_007'}),
      source.saveUnread({'n_007'}),
    ]);

    final saved = await source.savedState();
    expect(saved.read, {'n_001', 'n_006'});
    expect(saved.unread, {'n_003', 'n_007'});
  });

  test('corrupt data under a key is treated as nothing saved there', () async {
    useStore({
      ReadStateStorageService.readKey: 'not a list',
      ReadStateStorageService.unreadKey: ['n_002'],
    });
    final saved = await build().savedState();
    expect(saved.read, isEmpty);
    expect(saved.unread, {'n_002'});
  });

  test('a failed save is reported and does not block later saves', () async {
    SharedPreferencesAsyncPlatform.instance = _FailingOnceStore();
    final source = build();

    await expectLater(source.saveRead({'n_001'}), throwsA(isA<StateError>()));
    await source.saveRead({'n_003'});

    expect((await source.savedState()).read, {'n_003'});
  });
}

/// An in-memory store whose first write throws, like a full disk.
base class _FailingOnceStore extends InMemorySharedPreferencesAsync {
  _FailingOnceStore() : super.empty();

  var _failed = false;

  @override
  Future<bool> setStringList(
    String key,
    List<String> value,
    SharedPreferencesOptions options,
  ) {
    if (!_failed) {
      _failed = true;
      throw StateError('disk full');
    }
    return super.setStringList(key, value, options);
  }
}
