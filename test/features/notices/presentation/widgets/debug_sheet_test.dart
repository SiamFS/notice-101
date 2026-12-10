import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/debug/debug_switches.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_screen.dart';

import '../../../../../testing/fakes/fake_notices_repository.dart';
import '../../../../../testing/pump_app.dart';

void main() {
  setUpAll(setUpLocalization);

  /// Opens the sheet the way a developer does: a long press on the title.
  Future<DebugSwitches> openSheet(
    WidgetTester tester, {
    void Function(DebugSwitches switches)? before,
  }) async {
    await pumpApp(
      tester,
      const NoticesScreen(),
      overrides: [
        noticesRepositoryProvider.overrideWithValue(FakeNoticesRepository()),
      ],
    );
    final switches = ProviderScope.containerOf(
      tester.element(find.byType(NoticesScreen)),
    ).read(debugSwitchesProvider);
    before?.call(switches);

    await tester.longPress(find.text('Notices'));
    await tester.pumpAndSettle();
    expect(find.text('Debug switches'), findsOneWidget);
    return switches;
  }

  bool switchValue(WidgetTester tester, String title) => tester
      .widget<SwitchListTile>(
        find.ancestor(
          of: find.text(title),
          matching: find.byType(SwitchListTile),
        ),
      )
      .value;

  testWidgets('nothing debug-only shows on screen', (tester) async {
    await pumpApp(
      tester,
      const NoticesScreen(),
      overrides: [
        noticesRepositoryProvider.overrideWithValue(FakeNoticesRepository()),
      ],
    );

    expect(find.byIcon(Icons.bug_report_outlined), findsNothing);
    expect(find.text('Debug switches'), findsNothing);
  });

  for (final (title, isOn) in [
    ('Fail next load', (DebugSwitches s) => s.failNextLoad),
    ('Fail next save', (DebugSwitches s) => s.failNextSave),
  ]) {
    testWidgets('$title turns the switch on and off', (tester) async {
      final switches = await openSheet(tester);

      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(isOn(switches), isTrue);
      expect(switchValue(tester, title), isTrue);
      // Only the switch tapped, not the other one.
      expect(switches.failNextLoad && switches.failNextSave, isFalse);

      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(isOn(switches), isFalse);
    });
  }

  testWidgets('the sheet shows the switches as they currently are', (
    tester,
  ) async {
    await openSheet(tester, before: (s) => s.failNextSave = true);

    expect(switchValue(tester, 'Fail next load'), isFalse);
    expect(switchValue(tester, 'Fail next save'), isTrue);
  });
}
