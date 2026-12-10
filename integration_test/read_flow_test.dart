// The two key read flows, on a real device with real storage:
//   flutter test integration_test
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/config/dependencies.dart';
import 'package:notice_101/core/debug/debug_switches.dart';
import 'package:notice_101/features/notices/data/services/read_state_storage_service.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:notice_101/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Short, so the flows run quickly, but long enough to see the skeleton.
const _mockDelay = Duration(milliseconds: 500);

/// Unread in the mock data.
const _title = 'Class rescheduled';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(EasyLocalization.ensureInitialized);

  setUp(() async {
    // Each flow starts like a fresh install: nothing read, English.
    await SharedPreferencesAsync().clear();
    await (await SharedPreferences.getInstance()).clear();
  });

  /// Starts the app as main() does, but always online, so the flows don't
  /// depend on the test device's network.
  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutomaticRetry,
        overrides: appOverrides(
          preferences: SharedPreferencesAsync(),
          checkConnectivity: () async => [ConnectivityResult.wifi],
          mockDelay: _mockDelay,
        ),
        child: localizedApp(),
      ),
    );
  }

  /// Pumps frames until [finder] finds something. The mock answers on a
  /// real timer here, so pumpAndSettle alone would return too early.
  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (finder.evaluate().isNotEmpty) return;
    }
    fail('Timed out waiting for $finder');
  }

  Finder newLabelOf(String title) => find.descendant(
    of: find.ancestor(of: find.text(title), matching: find.byType(NoticeCard)),
    matching: find.text('New'),
  );

  Future<Set<String>> savedReadIds() async =>
      (await SharedPreferencesAsync().getStringList(
        ReadStateStorageService.readKey,
      ))?.toSet() ??
      {};

  /// Waits until the save of [id] has reached the phone's storage.
  Future<void> waitUntilSaved(WidgetTester tester, String id) async {
    for (var i = 0; i < 50; i++) {
      if ((await savedReadIds()).contains(id)) return;
      await tester.pump(const Duration(milliseconds: 100));
    }
    fail('$id was never saved on the phone');
  }

  testWidgets('a notice opened before a restart is still read after it', (
    tester,
  ) async {
    await launch(tester);
    // Translations load first, so the skeleton may take a few frames.
    await pumpUntil(tester, find.byType(SkeletonRow));

    await pumpUntil(tester, find.text(_title));
    expect(newLabelOf(_title), findsOneWidget);

    await tester.tap(find.text(_title));
    await tester.pump();
    expect(newLabelOf(_title), findsNothing, reason: 'read at once');

    await waitUntilSaved(tester, 'n_001');

    // A restart: every provider, and the mock server's memory, start again.
    await tester.pumpWidget(const SizedBox.shrink());
    await launch(tester);
    await pumpUntil(tester, find.text(_title));

    expect(newLabelOf(_title), findsNothing);
  });

  testWidgets('a failed save rolls back, and Retry saves it', (tester) async {
    await launch(tester);
    await pumpUntil(tester, find.text(_title));

    // Set directly rather than through the debug sheet, which only debug
    // builds have, so this also runs with --profile.
    ProviderScope.containerOf(tester.element(find.byType(NoticeCard).first))
            .read(debugSwitchesProvider)
            .failNextSave =
        true;

    await tester.tap(find.text(_title));
    await tester.pump();
    expect(newLabelOf(_title), findsNothing);

    await pumpUntil(tester, find.text("Couldn't mark as read"));
    await tester.pumpAndSettle();
    expect(newLabelOf(_title), findsOneWidget, reason: 'rolled back');
    expect(await savedReadIds(), isNot(contains('n_001')));

    await tester.tap(find.text('RETRY'));
    await tester.pump();
    expect(newLabelOf(_title), findsNothing);

    await waitUntilSaved(tester, 'n_001');
    expect(newLabelOf(_title), findsNothing);
  });
}
