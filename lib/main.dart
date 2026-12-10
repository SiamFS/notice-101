import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'config/dependencies.dart';
import 'core/l10n/app_locales.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    ProviderScope(
      retry: noAutomaticRetry,
      overrides: appOverrides(
        preferences: SharedPreferencesAsync(),
        checkConnectivity: Connectivity().checkConnectivity,
      ),
      child: localizedApp(),
    ),
  );
}

/// Riverpod 3 retries failed providers automatically. That would hide the
/// error state (a one-time debug failure would vanish on retry), so retrying
/// is left to the user's Retry button.
Duration? noAutomaticRetry(int retryCount, Object error) => null;

/// The app with its translations. Shared with the integration tests, so
/// they start the same app as [main].
Widget localizedApp() {
  return EasyLocalization(
    supportedLocales: AppLocales.supported,
    fallbackLocale: AppLocales.fallback,
    path: 'assets/translations',
    child: const App(),
  );
}
