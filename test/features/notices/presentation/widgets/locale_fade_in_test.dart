import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/features/notices/presentation/widgets/locale_fade_in.dart';

import '../../../../../testing/pump_app.dart';

void main() {
  setUpAll(setUpLocalization);

  Future<void> pumpFade(WidgetTester tester) => pumpApp(
    tester,
    LocaleFadeIn(
      child: Builder(builder: (context) => Text(context.tr('notices.title'))),
    ),
  );

  double opacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .descendant(
              of: find.byType(LocaleFadeIn),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  /// Changes the language without settling, so the fade can be inspected
  /// part-way through.
  Future<void> setLocale(WidgetTester tester, Locale locale) async {
    await tester.element(find.byType(LocaleFadeIn)).setLocale(locale);
    await tester.pump();
  }

  testWidgets('no fade when the screen first appears', (tester) async {
    await pumpFade(tester);

    expect(opacity(tester), 1);
  });

  testWidgets('fades from the page colour, not the black window behind', (
    tester,
  ) async {
    await pumpFade(tester);

    // The first box inside the widget, with the fade directly on top.
    final background = tester.widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(LocaleFadeIn),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    final context = tester.element(find.byType(LocaleFadeIn));
    expect(background.color, Theme.of(context).scaffoldBackgroundColor);
    expect(background.child, isA<FadeTransition>());
  });

  testWidgets('the screen fades in after the language changes', (tester) async {
    await pumpFade(tester);

    await setLocale(tester, AppLocales.bangla);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);
    expect(opacity(tester), greaterThan(0));
    expect(opacity(tester), lessThan(1));

    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
  });

  testWidgets('the screen below does not rebuild while the fade runs', (
    tester,
  ) async {
    var builds = 0;
    await pumpApp(
      tester,
      LocaleFadeIn(
        child: Builder(
          builder: (context) {
            builds++;
            return Text(context.tr('notices.title'));
          },
        ),
      ),
    );

    await setLocale(tester, AppLocales.bangla);
    await tester.pump(const Duration(milliseconds: 1));
    final buildsAfterSwitch = builds;
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }

    expect(builds, buildsAfterSwitch, reason: 'only opacity changes');
  });

  testWidgets('two quick switches end in the last language, fully shown', (
    tester,
  ) async {
    await pumpFade(tester);

    await setLocale(tester, AppLocales.bangla);
    await tester.pump(const Duration(milliseconds: 50));
    await setLocale(tester, AppLocales.english);
    await tester.pumpAndSettle();

    expect(find.text('Notices'), findsOneWidget);
    expect(opacity(tester), 1);
  });

  testWidgets('with animations turned off, the switch is instant', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpFade(tester);

    await setLocale(tester, AppLocales.bangla);
    // One more frame for the new translations; a running fade would be
    // near 0 here.
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);
    expect(opacity(tester), 1);
  });
}
