import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    // easy_localization stores the chosen locale in shared_preferences.
    SharedPreferences.setMockInitialValues({});
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('shows the Notices title and switches to Bangla', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: EasyLocalization(
          supportedLocales: AppLocales.supported,
          fallbackLocale: AppLocales.fallback,
          startLocale: AppLocales.english,
          path: 'assets/translations',
          child: const App(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notices'), findsOneWidget);

    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();

    expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
  });
}
