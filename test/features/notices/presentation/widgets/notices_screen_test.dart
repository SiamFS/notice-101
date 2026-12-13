import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/core/links/link_launcher.dart';
import 'package:notice_101/features/notices/domain/failures.dart';
import 'package:notice_101/features/notices/domain/models/notice_category.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_screen.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:notice_101/features/notices/presentation/widgets/unread_badge.dart';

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

  /// The unread count shows once, on the Unread chip, and nowhere else.
  void expectUnreadCount(String count, {String chipLabel = 'Unread'}) {
    expect(find.text(count), findsOneWidget);
    expect(
      find.descendant(of: chip(chipLabel), matching: find.text(count)),
      findsOneWidget,
    );
  }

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
    testWidgets('shows every notice and the unread count on the Unread chip', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.byType(NoticeCard), findsNWidgets(3));
      expectUnreadCount('2');
    });

    testWidgets('the app bar has no unread count beside the title', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(UnreadBadge),
        ),
        findsNothing,
      );
    });

    testWidgets('screen readers hear the unread count as a phrase', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester);

      // The chip merges its badge into one node: "Unread, 2 unread".
      expect(tester.getSemantics(chip('Unread')).label, 'Unread\n2 unread');
      semantics.dispose();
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
      expectUnreadCount('২', chipLabel: 'অপঠিত');
    });

    testWidgets('the language button names the language it switches to', (
      tester,
    ) async {
      await pumpScreen(tester);
      expect(find.text('বাং'), findsOneWidget);

      await tester.tap(find.text('বাং'));
      await tester.pumpAndSettle();
      expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.text('বাং'), findsNothing);

      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      expect(find.text('Notices'), findsOneWidget);
      expect(find.text('বাং'), findsOneWidget);
    });

    testWidgets('an open notice stays open through the language switch', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Exam routine published'));
      await tester.pumpAndSettle();
      expect(find.text('The routine for the final exams is out.'), findsOne);

      await tester.tap(find.text('বাং'));
      await tester.pumpAndSettle();

      // Only an open card shows its body, now in Bangla.
      expect(
        find.text('ফাইনাল পরীক্ষার রুটিন প্রকাশ করা হয়েছে।'),
        findsOneWidget,
      );
    });

    testWidgets('screen readers hear the language button as a full phrase', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester);

      final button = find.ancestor(
        of: find.text('বাং'),
        matching: find.byType(IconButton),
      );
      // Read out from the tooltip; the short label itself is hidden.
      final node = tester.getSemantics(button);
      expect(node.tooltip, 'Switch to Bangla');
      expect(node.label, isEmpty);
      expect(find.bySemanticsLabel('বাং'), findsNothing);
      semantics.dispose();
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
      expectUnreadCount('2');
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

  group('marking read', () {
    const body = 'The routine for the final exams is out.';

    Finder markAllRead() => find.widgetWithText(TextButton, 'Mark all read');

    bool markAllReadEnabled(WidgetTester tester) =>
        tester.widget<TextButton>(markAllRead()).onPressed != null;

    testWidgets('opening an unread notice marks it read at once', (
      tester,
    ) async {
      repository.holdSave = Completer<void>();
      await pumpScreen(tester);

      await tester.tap(find.text('Exam routine published'));
      await tester.pumpAndSettle();

      // Before the save has finished.
      expect(find.text(body), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expectUnreadCount('1');

      repository.holdSave!.complete();
      await tester.pumpAndSettle();
      expect(repository.markReadCalls, ['a']);
      expectUnreadCount('1');
    });

    testWidgets('a quick second tap closes the notice without a request', (
      tester,
    ) async {
      repository.holdSave = Completer<void>();
      await pumpScreen(tester);

      await tester.tap(find.text('Exam routine published'));
      await tester.pump();
      await tester.tap(find.text('Exam routine published'));
      repository.holdSave!.complete();
      await tester.pumpAndSettle();

      expect(repository.markReadCalls, ['a']);
    });

    testWidgets('a failed save rolls back, and Retry saves it', (tester) async {
      repository.failNextSave = const NetworkFailure();
      await pumpScreen(tester);

      await tester.tap(find.text('Exam routine published'));
      await tester.pumpAndSettle();

      expect(find.text('New'), findsNWidgets(2));
      expectUnreadCount('2');
      expect(find.text(body), findsNothing, reason: 'the card closes again');
      expect(find.text("Couldn't mark as read"), findsOneWidget);

      await tester.tap(find.text('RETRY'));
      await tester.pumpAndSettle();

      expect(repository.markReadCalls, ['a', 'a']);
      expect(find.text('New'), findsOneWidget);
    });

    testWidgets('the snackbar closes by itself after a few seconds', (
      tester,
    ) async {
      repository.failNextSave = const NetworkFailure();
      await pumpScreen(tester);
      await tester.tap(find.text('Exam routine published'));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't mark as read"), findsOneWidget);

      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't mark as read"), findsNothing);
    });

    testWidgets('with a screen reader on, the snackbar stays until used', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      repository.failNextSave = const NetworkFailure();
      await pumpScreen(tester);
      await tester.tap(find.text('Exam routine published'));
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't mark as read"), findsOneWidget);
    });

    testWidgets('re-opening while a save is in flight sends one request', (
      tester,
    ) async {
      repository.holdSave = Completer<void>();
      await pumpScreen(tester);

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Exam routine published'));
        await tester.pump();
      }
      repository.holdSave!.complete();
      await tester.pumpAndSettle();

      expect(repository.markReadCalls, ['a']);
      expect(find.text(body), findsOneWidget, reason: 'open, close, open');
    });

    testWidgets('a second failure replaces the first snackbar', (tester) async {
      await pumpScreen(tester);

      repository.failNextSave = const NetworkFailure();
      await tester.tap(find.text('Exam routine published'));
      await tester.pumpAndSettle();
      repository.failNextSave = const NetworkFailure();
      await tester.tap(find.text('New live class added'));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't mark as read"), findsOneWidget);
    });

    testWidgets('Mark all read marks every notice, then turns off', (
      tester,
    ) async {
      repository.holdSave = Completer<void>();
      await pumpScreen(tester);
      expect(markAllReadEnabled(tester), isTrue);

      await tester.tap(markAllRead());
      await tester.pumpAndSettle();

      expect(find.text('New'), findsNothing);
      expect(find.text('2'), findsNothing);
      expect(markAllReadEnabled(tester), isFalse);

      repository.holdSave!.complete();
      await tester.pumpAndSettle();
      expect(repository.markAllReadCalls, hasLength(1));
      expect(markAllReadEnabled(tester), isFalse, reason: 'nothing unread');
    });

    testWidgets('a failed Mark all read restores every notice, and Retry '
        'saves them', (tester) async {
      repository.failNextSave = const ServerFailure(500);
      await pumpScreen(tester);

      await tester.tap(markAllRead());
      await tester.pumpAndSettle();

      expect(find.text('New'), findsNWidgets(2));
      expect(find.text("Couldn't mark all as read"), findsOneWidget);

      await tester.tap(find.text('RETRY'));
      await tester.pumpAndSettle();

      expect(repository.markAllReadCalls, hasLength(2));
      expect(find.text('New'), findsNothing);
    });

    testWidgets('Mark all read is off while a notice is saving', (
      tester,
    ) async {
      repository.holdSave = Completer<void>();
      await pumpScreen(tester);

      await tester.tap(find.text('Exam routine published'));
      await tester.pumpAndSettle();
      expect(markAllReadEnabled(tester), isFalse);

      repository.holdSave!.complete();
      await tester.pumpAndSettle();
      expect(markAllReadEnabled(tester), isTrue);
    });

    testWidgets('Mark all read is hidden while loading and on errors', (
      tester,
    ) async {
      repository
        ..holdFetch = Completer<void>()
        ..failNextFetch = const NetworkFailure();
      await pumpScreen(tester);
      expect(markAllRead(), findsNothing);

      repository.holdFetch!.complete();
      await tester.pumpAndSettle();
      expect(find.text("Couldn't load notices"), findsOneWidget);
      expect(markAllRead(), findsNothing);
    });

    testWidgets('Mark all read is off when the Unread list is caught up', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(chip('Unread'));
      await tester.pumpAndSettle();

      await tester.tap(markAllRead());
      await tester.pumpAndSettle();

      expect(find.text("You're all caught up"), findsOneWidget);
      expect(markAllReadEnabled(tester), isFalse);
    });

    for (final (locale, title, markAllLabel) in [
      (AppLocales.english, 'Notices', 'Mark all read'),
      (AppLocales.bangla, 'বিজ্ঞপ্তি', 'সব পঠিত করুন'),
    ]) {
      testWidgets('the title is never cut off on a small phone at double '
          'text size in ${locale.languageCode}', (tester) async {
        usePhoneScreen(tester);
        await pumpApp(
          tester,
          const NoticesScreen(),
          overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
          locale: locale,
          textScale: 2,
        );

        // An overflow would fail the test as an uncaught layout error.
        expect(find.widgetWithText(TextButton, markAllLabel), findsOneWidget);
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(title),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
      });
    }
  });

  group('opening an attachment', () {
    const body = 'The routine for the final exams is out.';

    Future<void> pumpWithAttachment(
      WidgetTester tester, {
      LinkLauncher? launcher,
    }) {
      repository.feed = testFeed([
        examUnread.copyWith(
          link: Uri.parse('https://example.com/exam-routine.pdf'),
        ),
        classUnread,
        generalRead,
      ]);
      return pumpApp(
        tester,
        const NoticesScreen(),
        overrides: [
          noticesRepositoryProvider.overrideWithValue(repository),
          linkLauncherProvider.overrideWithValue(launcher ?? (_) async => true),
        ],
      );
    }

    testWidgets('marks the notice read at once and keeps it closed', (
      tester,
    ) async {
      repository.holdSave = Completer<void>();
      await pumpWithAttachment(tester);

      await tester.tap(find.text('exam-routine.pdf'));
      await tester.pumpAndSettle();

      expect(find.text('New'), findsOneWidget);
      expectUnreadCount('1');
      expect(find.text(body), findsNothing);

      repository.holdSave!.complete();
      await tester.pumpAndSettle();
      expect(repository.markReadCalls, ['a']);
    });

    testWidgets('that fails leaves the notice unread', (tester) async {
      await pumpWithAttachment(tester, launcher: (_) async => false);

      await tester.tap(find.text('exam-routine.pdf'));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't open the attachment"), findsOneWidget);
      expectUnreadCount('2');
      expect(repository.markReadCalls, isEmpty);
    });

    testWidgets('rolls back when the save fails, and Retry saves it', (
      tester,
    ) async {
      repository.failNextSave = const NetworkFailure();
      await pumpWithAttachment(tester);

      await tester.tap(find.text('exam-routine.pdf'));
      await tester.pumpAndSettle();
      expectUnreadCount('2');
      expect(find.text("Couldn't mark as read"), findsOneWidget);

      await tester.tap(find.text('RETRY'));
      await tester.pumpAndSettle();
      expectUnreadCount('1');
      expect(repository.markReadCalls, ['a', 'a']);
    });

    testWidgets('still marks it read if its card left the screen meanwhile', (
      tester,
    ) async {
      final opening = Completer<bool>();
      await pumpWithAttachment(tester, launcher: (_) => opening.future);

      await tester.tap(find.text('exam-routine.pdf'));
      await tester.tap(chip('Classes'));
      await tester.pumpAndSettle();
      expect(find.text('exam-routine.pdf'), findsNothing);

      opening.complete(true);
      await tester.pumpAndSettle();
      expect(repository.markReadCalls, ['a']);
      expectUnreadCount('1');
    });

    testWidgets('under Unread, the notice leaves the list', (tester) async {
      await pumpWithAttachment(tester);
      await tester.tap(chip('Unread'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('exam-routine.pdf'));
      await tester.pumpAndSettle();

      expect(find.text('Exam routine published'), findsNothing);
      expect(find.text('New live class added'), findsOneWidget);
    });
  });

  group('swiping', () {
    Future<void> swipe(
      WidgetTester tester,
      String title, {
      bool left = false,
    }) async {
      await tester.drag(find.text(title), Offset(left ? -500 : 500, 0));
      await tester.pumpAndSettle();
    }

    Finder newLabelOf(String title) => find.descendant(
      of: find.ancestor(
        of: find.text(title),
        matching: find.byType(NoticeCard),
      ),
      matching: find.text('New'),
    );

    testWidgets('an unread notice becomes read and stays in the list; Undo '
        'makes it unread again', (tester) async {
      await pumpScreen(tester);

      await swipe(tester, 'Exam routine published');

      expect(find.byType(NoticeCard), findsNWidgets(3));
      expect(newLabelOf('Exam routine published'), findsNothing);
      expectUnreadCount('1');
      expect(find.text('Marked as read'), findsOneWidget);

      await tester.tap(find.text('UNDO'));
      await tester.pumpAndSettle();

      expect(repository.markUnreadCalls, ['a']);
      expect(newLabelOf('Exam routine published'), findsOneWidget);
      expectUnreadCount('2');
    });

    testWidgets('a read notice swiped the other way becomes unread', (
      tester,
    ) async {
      await pumpScreen(tester);

      await swipe(tester, 'Holiday notice', left: true);

      expect(repository.markUnreadCalls, ['c']);
      expect(newLabelOf('Holiday notice'), findsOneWidget);
      expectUnreadCount('3');
      expect(find.text('Marked as unread'), findsOneWidget);
    });

    testWidgets('Undo waits for the save, so it never races it', (
      tester,
    ) async {
      repository.holdSave = Completer<void>();
      await pumpScreen(tester);

      await swipe(tester, 'Exam routine published');

      expect(newLabelOf('Exam routine published'), findsNothing);
      expect(find.text('UNDO'), findsNothing);

      repository.holdSave!.complete();
      await tester.pumpAndSettle();
      expect(find.text('UNDO'), findsOneWidget);
    });

    testWidgets('a failed swipe rolls back, and Retry saves it', (
      tester,
    ) async {
      repository.failNextSave = const NetworkFailure();
      await pumpScreen(tester);

      await swipe(tester, 'Holiday notice');

      expect(newLabelOf('Holiday notice'), findsNothing);
      expect(find.text("Couldn't mark as unread"), findsOneWidget);

      await tester.tap(find.text('RETRY'));
      await tester.pumpAndSettle();

      expect(repository.markUnreadCalls, ['c', 'c']);
      expect(newLabelOf('Holiday notice'), findsOneWidget);
    });

    testWidgets('under Unread, a notice swiped read leaves the list', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(chip('Unread'));
      await tester.pumpAndSettle();

      await swipe(tester, 'Exam routine published');

      expect(find.text('Exam routine published'), findsNothing);
      expect(find.byType(NoticeCard), findsOneWidget);
    });

    testWidgets('screen readers get the swipe as an action on the notice', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester);

      tester.semantics.customAction(
        find.semantics.byLabel(RegExp('Exam routine published')),
        const CustomSemanticsAction(label: 'Mark as read'),
      );
      await tester.pumpAndSettle();

      expect(repository.markReadCalls, ['a']);
      expect(newLabelOf('Exam routine published'), findsNothing);

      tester.semantics.customAction(
        find.semantics.byLabel(RegExp('Holiday notice')),
        const CustomSemanticsAction(label: 'Mark as unread'),
      );
      await tester.pumpAndSettle();

      expect(repository.markUnreadCalls, ['c']);
      semantics.dispose();
    });
  });
}
