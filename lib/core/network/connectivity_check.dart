import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Whether the phone has any network connection, from a connectivity_plus
/// check such as `Connectivity().checkConnectivity`.
///
/// This sees network interfaces, not real internet access: Wi-Fi without
/// internet still counts as online. That's enough for the mock API, which
/// only needs airplane mode to fail. If the plugin itself fails, assume
/// online and let the request run rather than block the app.
Future<bool> hasNetworkConnection(
  Future<List<ConnectivityResult>> Function() check,
) async {
  try {
    final results = await check();
    return results.any((result) => result != ConnectivityResult.none);
  } catch (error) {
    if (kDebugMode) debugPrint('Connectivity check failed: $error');
    return true;
  }
}
