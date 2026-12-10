import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:notice_101/config/dependencies.dart';
import 'package:notice_101/core/debug/debug_switches.dart';
import 'package:notice_101/features/notices/data/repositories/notices_repository_remote.dart';
import 'package:notice_101/features/notices/domain/failures.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/routing/router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Tests the app's real wiring (the same overrides main.dart uses), so a
/// broken override fails here instead of at runtime.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<ConnectivityResult> connectivity;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    connectivity = [ConnectivityResult.wifi];
  });

  /// A fresh container is a fresh app start; the in-memory store is the
  /// phone's storage, which survives it.
  ProviderContainer startApp() {
    final container = ProviderContainer.test(
      overrides: appOverrides(
        preferences: SharedPreferencesAsync(),
        checkConnectivity: () async => connectivity,
        mockDelay: Duration.zero,
      ),
    );
    return container;
  }

  test('the repository resolves to the real implementation', () {
    final container = startApp();
    expect(
      container.read(noticesRepositoryProvider),
      isA<NoticesRepositoryRemote>(),
    );
  });

  test('loads the 12 mock notices from the bundled asset', () async {
    final feed = await startApp()
        .read(noticesRepositoryProvider)
        .fetchNotices();
    expect(feed.notices, hasLength(12));
  });

  test('a notice marked read stays read after an app restart', () async {
    await startApp().read(noticesRepositoryProvider).markRead('n_001');

    final feed = await startApp()
        .read(noticesRepositoryProvider)
        .fetchNotices();

    expect(feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
  });

  test('a notice that starts read and is marked unread stays unread after '
      'an app restart', () async {
    // n_002 is read in the mock data.
    await startApp().read(noticesRepositoryProvider).markUnread('n_002');

    final feed = await startApp()
        .read(noticesRepositoryProvider)
        .fetchNotices();

    expect(feed.notices.firstWhere((n) => n.id == 'n_002').isRead, isFalse);
  });

  test('the debug switch the UI sets is the one the mock API reads', () {
    final container = startApp();
    container.read(debugSwitchesProvider).failNextLoad = true;

    expect(
      container.read(noticesRepositoryProvider).fetchNotices(),
      throwsA(isA<ServerFailure>()),
    );
  });

  test('airplane mode reaches the repository as a NetworkFailure', () {
    connectivity = [ConnectivityResult.none];

    expect(
      startApp().read(noticesRepositoryProvider).fetchNotices(),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('the router is provided, not a global, and starts at /', () {
    final router = startApp().read(routerProvider);

    expect(router, isA<GoRouter>());
    expect(router.routeInformationProvider.value.uri.path, '/');
  });
}
