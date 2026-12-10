import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../testing/fakes/fake_notices_repository.dart';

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
        overrides: [
          noticesRepositoryProvider.overrideWithValue(FakeNoticesRepository()),
        ],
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

    await tester.tap(find.byTooltip('Switch to Bangla'));
    await tester.pumpAndSettle();

    expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);
    expect(find.byTooltip('ইংরেজিতে দেখুন'), findsOneWidget);

    // app.dart wires material_ui's localization delegates by hand (see the
    // comment there). If that wiring breaks, Material widgets lose their
    // Bangla strings, so check they resolve.
    final context = tester.element(find.byType(Scaffold));
    expect(MaterialLocalizations.of(context), isNotNull);
    expect(Localizations.localeOf(context), AppLocales.bangla);
  });
}
