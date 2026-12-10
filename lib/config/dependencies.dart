import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/debug/debug_switches.dart';
import '../core/network/connectivity_check.dart';
import '../core/network/dio_provider.dart';
import '../features/notices/data/mock/mock_notices_adapter.dart';
import '../features/notices/data/repositories/notices_repository_remote.dart';
import '../features/notices/data/services/notices_api_client.dart';
import '../features/notices/data/services/read_state_storage_service.dart';
import '../features/notices/domain/repositories/notices_repository.dart';

/// The app's wiring, and the only place that knows about the data layer.
/// Presentation reads `noticesRepositoryProvider` and never imports data/.
///
/// Kept out of main.dart so a test can build exactly the same wiring.
List<Override> appOverrides({
  required SharedPreferencesAsync preferences,
  required Future<List<ConnectivityResult>> Function() checkConnectivity,
  Duration mockDelay = kMockDelay,
}) {
  // One store shared by the mock API (to start with the saved read state)
  // and the repository (to save new changes).
  final readStateStorage = ReadStateStorageService(preferences);

  return [
    // A real backend would only drop this override.
    dioProvider.overrideWith((ref) {
      final dio = createDio(
        adapter: MockNoticesAdapter(
          switches: ref.watch(debugSwitchesProvider),
          isOnline: () => hasNetworkConnection(checkConnectivity),
          loadSavedState: readStateStorage.savedState,
          delay: mockDelay,
        ),
      );
      ref.onDispose(dio.close);
      return dio;
    }),
    noticesRepositoryProvider.overrideWith(
      (ref) => NoticesRepositoryRemote(
        apiClient: NoticesApiClient(ref.watch(dioProvider)),
        readStateStorage: readStateStorage,
      ),
    ),
  ];
}
