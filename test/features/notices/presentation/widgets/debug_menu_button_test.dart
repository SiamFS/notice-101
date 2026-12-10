import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/debug/debug_switches.dart';
import 'package:notice_101/features/notices/presentation/widgets/debug_menu_button.dart';

import '../../../../../testing/pump_app.dart';

void main() {
  setUpAll(setUpLocalization);

  Future<ProviderContainer> pumpButton(WidgetTester tester) async {
    await pumpApp(
      tester,
      Scaffold(appBar: AppBar(actions: const [DebugMenuButton()])),
    );
    return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
  }

  testWidgets('Fail next load turns the switch on and off', (tester) async {
    final container = await pumpButton(tester);
    final switches = container.read(debugSwitchesProvider);

    await tester.tap(find.byTooltip('Debug menu'));
    await tester.pumpAndSettle();
    expect(find.text('Debug switches'), findsOneWidget);

    await tester.tap(find.text('Fail next load'));
    await tester.pumpAndSettle();
    expect(switches.failNextLoad, isTrue);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );

    await tester.tap(find.text('Fail next load'));
    await tester.pumpAndSettle();
    expect(switches.failNextLoad, isFalse);
  });

  testWidgets('the sheet shows the switch as it currently is', (tester) async {
    final container = await pumpButton(tester);
    container.read(debugSwitchesProvider).failNextLoad = true;

    await tester.tap(find.byTooltip('Debug menu'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });
}
