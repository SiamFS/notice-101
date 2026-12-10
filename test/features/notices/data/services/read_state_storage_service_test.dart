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

  test('nothing saved yet gives an empty set', () async {
    useStore({});
    expect(await build().readIds(), isEmpty);
  });

  test('saved ids are added to and read back', () async {
    useStore({});
    final source = build();

    await source.addIds({'n_001'});
    await source.addIds({'n_003', 'n_001'});

    expect(await source.readIds(), {'n_001', 'n_003'});
  });

  test('saved ids survive a new instance (an app restart)', () async {
    useStore({});
    await build().addIds({'n_001'});

    expect(await build().readIds(), {'n_001'});
  });

  test('uses the read_notice_ids key', () async {
    useStore({});
    await build().addIds({'n_002'});

    final prefs = SharedPreferencesAsync();
    expect(await prefs.getStringList(ReadStateStorageService.key), ['n_002']);
  });

  test('two saves at once both survive (no lost update)', () async {
    useStore({});
    final source = build();

    await Future.wait([
      source.addIds({'n_001'}),
      source.addIds({'n_003'}),
      source.addIds({'n_006', 'n_007'}),
    ]);

    expect(await source.readIds(), {'n_001', 'n_003', 'n_006', 'n_007'});
  });

  test('corrupt data under the key is treated as nothing saved', () async {
    useStore({ReadStateStorageService.key: 'not a list'});
    expect(await build().readIds(), isEmpty);
  });

  test('a failed save is reported and does not block later saves', () async {
    SharedPreferencesAsyncPlatform.instance = _FailingOnceStore();
    final source = build();

    await expectLater(source.addIds({'n_001'}), throwsA(isA<StateError>()));
    await source.addIds({'n_003'});

    expect(await source.readIds(), {'n_003'});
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
