import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Call once per test file, in `setUpAll`, before [pumpApp].
Future<void> setUpLocalization() async {
  // easy_localization keeps the chosen language in shared_preferences.
  SharedPreferences.setMockInitialValues({});
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
}

/// Shows [child] inside the same localization, theme and provider setup as
/// the app, with automatic retry off as in main.dart.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  Locale locale = AppLocales.english,
  ThemeData? theme,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      retry: (retryCount, error) => null,
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        fallbackLocale: AppLocales.fallback,
        startLocale: locale,
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const _FileAssetLoader(),
        child: Builder(
          builder: (context) => MaterialApp(
            theme: theme ?? AppTheme.light,
            localizationsDelegates: [
              context.localizationDelegates.first,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Makes the test screen the size of a small phone (360 x 640 dp), so
/// layout tests check the width students actually have.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Switches the running app's language, as the app bar button does.
Future<void> switchLocale(WidgetTester tester, Locale locale) async {
  final context = tester.element(find.byType(Scaffold).first);
  await context.setLocale(locale);
  await tester.pumpAndSettle();
}

/// Reads the real translation files straight from disk. The default loader
/// goes through the asset bundle, whose I/O doesn't finish inside a widget
/// test's fake clock, so the screen would never get past loading.
class _FileAssetLoader extends AssetLoader {
  const _FileAssetLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async {
    final file = File('$path/${locale.languageCode}.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}
