import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/features/notices/domain/failures.dart';
import 'package:notice_101/features/notices/domain/models/notice_category.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_screen.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';

import '../../../../../testing/fakes/fake_notices_repository.dart';
import '../../../../../testing/pump_app.dart';

void main() {
  setUpAll(setUpLocalization);

  late FakeNoticesRepository repository;

  final examUnread = testNotice(
    id: 'a',
    category: NoticeCategory.exams,
    titleEn: 'Exam routine published',
  );
  final classUnread = testNotice(
    id: 'b',
    category: NoticeCategory.classes,
    titleEn: 'New live class added',
  );
  final generalRead = testNotice(
    id: 'c',
    category: NoticeCategory.general,
    titleEn: 'Holiday notice',
    isRead: true,
  );

  setUp(() {
    repository = FakeNoticesRepository(
      feed: testFeed([examUnread, classUnread, generalRead]),
    );
  });

  Future<void> pumpScreen(WidgetTester tester) => pumpApp(
    tester,
    const NoticesScreen(),
    overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
  );

  /// The visible chip with [label], not the same word inside a card.
  Finder chip(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(ChoiceChip));

  Future<void> pullToRefresh(WidgetTester tester) async {
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 400),
      1000,
    );
    // Let the indicator reach its armed position and start the refresh.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  group('loading', () {
    testWidgets('shows only the title and five skeleton rows', (tester) async {
      repository.holdFetch = Completer<void>();
      await pumpScreen(tester);

      expect(find.text('Notices'), findsOneWidget);
      expect(find.byType(SkeletonRow), findsNWidgets(NoticesSkeleton.rowCount));
      expect(NoticesSkeleton.rowCount, 5);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.byType(NoticeCard), findsNothing);

      repository.holdFetch!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonRow), findsNothing);
      expect(find.byType(NoticeCard), findsNWidgets(3));
    });
  });

  group('list', () {
    testWidgets('shows every notice and the unread count by the title', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.byType(NoticeCard), findsNWidgets(3));
      // Once by the title, once on the Unread chip.
      expect(find.text('2'), findsNWidgets(2));
    });

    testWidgets('the Unread chip shows only unread notices', (tester) async {
      await pumpScreen(tester);

      await tester.tap(chip('Unread'));
      await tester.pumpAndSettle();

      expect(find.text('Exam routine published'), findsOneWidget);
      expect(find.text('New live class added'), findsOneWidget);
      expect(find.text('Holiday notice'), findsNothing);
    });

    testWidgets('a category chip shows only that category', (tester) async {
      await pumpScreen(tester);

      await tester.tap(chip('Classes'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeCard), findsOneWidget);
      expect(find.text('New live class added'), findsOneWidget);
    });

    testWidgets('switching to Bangla translates chips and counts', (
      tester,
    ) async {
      await pumpScreen(tester);

      await switchLocale(tester, AppLocales.bangla);

      expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);
      expect(chip('অপঠিত'), findsOneWidget);
      expect(find.text('২'), findsNWidgets(2));
    });

    testWidgets('chips wrap instead of overflowing at double text size', (
      tester,
    ) async {
      usePhoneScreen(tester);
      await pumpApp(
        tester,
        const NoticesScreen(),
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
        locale: AppLocales.bangla,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('empty and caught up', () {
    testWidgets('no notices at all shows the empty view without chips', (
      tester,
    ) async {
      repository.feed = testFeed([]);
      await pumpScreen(tester);

      expect(find.text('No notices yet'), findsOneWidget);
      expect(
        find.text('New notices from your school show up here'),
        findsOneWidget,
      );
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.text("You're all caught up"), findsNothing);
    });

    testWidgets('Unread with nothing unread says all caught up', (
      tester,
    ) async {
      repository.feed = testFeed([generalRead]);
      await pumpScreen(tester);

      await tester.tap(chip('Unread'));
      await tester.pumpAndSettle();

      expect(find.text("You're all caught up"), findsOneWidget);
      expect(find.text('No notices yet'), findsNothing);
      // The chips stay, so the student can switch back.
      expect(chip('All'), findsOneWidget);
    });

    testWidgets('the empty view can be pulled to refresh', (tester) async {
      repository.feed = testFeed([]);
      await pumpScreen(tester);
      repository.feed = testFeed([examUnread]);

      await pullToRefresh(tester);
      await tester.pumpAndSettle();

      expect(find.byType(NoticeCard), findsOneWidget);
    });
  });

  group('error', () {
    testWidgets('a failed load shows the error view with Retry', (
      tester,
    ) async {
      repository.failNextFetch = const NetworkFailure();
      await pumpScreen(tester);

      expect(find.text("Couldn't load notices"), findsOneWidget);
      expect(find.text('Check your connection and try again.'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing);
      // No raw error text reaches the screen.
      expect(find.textContaining('Failure'), findsNothing);
    });

    testWidgets('Retry shows the skeleton again, then the list', (
      tester,
    ) async {
      repository.failNextFetch = const NetworkFailure();
      await pumpScreen(tester);
      repository.holdFetch = Completer<void>();

      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(find.byType(SkeletonRow), findsNWidgets(5));
      expect(find.text("Couldn't load notices"), findsNothing);

      repository.holdFetch!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(NoticeCard), findsNWidgets(3));
    });

    testWidgets('the error view can be pulled to refresh', (tester) async {
      repository.failNextFetch = const NetworkFailure();
      await pumpScreen(tester);

      await pullToRefresh(tester);
      await tester.pumpAndSettle();

      expect(find.byType(NoticeCard), findsNWidgets(3));
    });
  });

  group('refresh', () {
    testWidgets('keeps the list on screen while it reloads', (tester) async {
      await pumpScreen(tester);
      repository.holdFetch = Completer<void>();

      await pullToRefresh(tester);

      expect(repository.fetchCount, 2);
      expect(find.byType(NoticeCard), findsNWidgets(3));
      expect(find.byType(SkeletonRow), findsNothing);

      repository.holdFetch!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('a failed refresh shows the error view, not the old list', (
      tester,
    ) async {
      await pumpScreen(tester);
      repository.failNextFetch = const NetworkFailure();

      await pullToRefresh(tester);
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load notices"), findsOneWidget);
      expect(find.byType(NoticeCard), findsNothing);
      // The count would describe notices that aren't on screen.
      expect(find.text('2'), findsNothing);
    });

    testWidgets('Retry after a failed refresh shows the skeleton, then the '
        'list', (tester) async {
      await pumpScreen(tester);
      repository.failNextFetch = const NetworkFailure();
      await pullToRefresh(tester);
      await tester.pumpAndSettle();
      repository.holdFetch = Completer<void>();

      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(find.byType(SkeletonRow), findsNWidgets(5));
      expect(find.byType(NoticeCard), findsNothing);

      repository.holdFetch!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(NoticeCard), findsNWidgets(3));
      expect(find.text('2'), findsNWidgets(2));
    });

    testWidgets('the selected filter survives a refresh', (tester) async {
      await pumpScreen(tester);
      await tester.tap(chip('Unread'));
      await tester.pumpAndSettle();

      await pullToRefresh(tester);
      await tester.pumpAndSettle();

      expect(find.byType(NoticeCard), findsNWidgets(2));
    });
  });
}
