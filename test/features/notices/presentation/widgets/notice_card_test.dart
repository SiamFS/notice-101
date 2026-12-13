import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/core/links/link_launcher.dart';
import 'package:notice_101/features/notices/domain/models/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';

import '../../../../../testing/fakes/fake_notices_repository.dart';
import '../../../../../testing/pump_app.dart';

void main() {
  setUpAll(setUpLocalization);

  Future<void> pumpCard(
    WidgetTester tester,
    Notice notice, {
    Locale locale = AppLocales.english,
    double textScale = 1,
    LinkLauncher? launcher,
    FakeNoticesRepository? repository,
  }) => pumpApp(
    tester,
    Scaffold(
      body: ListView(
        children: [NoticeCard(notice: notice, serverTime: testServerTime)],
      ),
    ),
    // Opening a card saves it as read, which goes through the repository.
    overrides: [
      noticesRepositoryProvider.overrideWithValue(
        repository ?? FakeNoticesRepository(feed: testFeed([notice])),
      ),
      // Never the real launcher: a test must not open a browser.
      linkLauncherProvider.overrideWithValue(launcher ?? (_) async => true),
    ],
    locale: locale,
    textScale: textScale,
  );

  double cardOpacity(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(NoticeCard),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  testWidgets('an unread notice shows its title, meta line and New', (
    tester,
  ) async {
    await pumpCard(tester, testNotice());

    expect(find.text('Exam routine published'), findsOneWidget);
    expect(find.text('2 h ago · Exams'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(cardOpacity(tester), 1);
  });

  testWidgets('a read notice has no New label and fades back', (tester) async {
    await pumpCard(tester, testNotice(isRead: true));

    expect(find.text('New'), findsNothing);
    expect(cardOpacity(tester), lessThan(1));
  });

  testWidgets('unread notices are announced as Unread', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpCard(tester, testNotice());

    expect(find.bySemanticsLabel(RegExp('^Unread')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('read notices are not announced as Unread', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpCard(tester, testNotice(isRead: true));

    expect(find.bySemanticsLabel(RegExp('Unread')), findsNothing);
    semantics.dispose();
  });

  testWidgets('tapping opens the full text in place; tapping again closes', (
    tester,
  ) async {
    await pumpCard(tester, testNotice(isRead: true));
    const body = 'The routine for the final exams is out.';
    expect(find.text(body), findsNothing);

    await tester.tap(find.byType(NoticeCard));
    await tester.pumpAndSettle();
    expect(find.text(body), findsOneWidget);
    // An open notice is easy to read even when it has been read before.
    expect(cardOpacity(tester), 1);

    await tester.tap(find.byType(NoticeCard));
    await tester.pumpAndSettle();
    expect(find.text(body), findsNothing);
  });

  testWidgets('Bangla shows the Bangla text and Bangla digits', (tester) async {
    await pumpCard(tester, testNotice(), locale: AppLocales.bangla);

    expect(find.text('পরীক্ষার রুটিন প্রকাশিত'), findsOneWidget);
    expect(find.text('২ ঘণ্টা আগে · পরীক্ষা'), findsOneWidget);
    expect(find.text('নতুন'), findsOneWidget);
  });

  testWidgets('an open card stays open after switching language', (
    tester,
  ) async {
    await pumpCard(tester, testNotice());
    await tester.tap(find.byType(NoticeCard));
    await tester.pumpAndSettle();

    await switchLocale(tester, AppLocales.bangla);

    expect(
      find.text('ফাইনাল পরীক্ষার রুটিন প্রকাশ করা হয়েছে।'),
      findsOneWidget,
    );
  });

  testWidgets('a long Bangla title at double text size does not overflow', (
    tester,
  ) async {
    final notice = testNotice(
      titleBn:
          'পরীক্ষার রুটিন প্রকাশিত হয়েছে এবং সবাইকে সময়মতো উপস্থিত থাকতে হবে',
    );
    usePhoneScreen(tester);
    await pumpCard(tester, notice, locale: AppLocales.bangla, textScale: 2);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(NoticeCard));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('attachment chip', () {
    final link = Uri.parse('https://example.com/notices/exam-routine.pdf');
    const body = 'The routine for the final exams is out.';

    testWidgets('a notice with a link shows its file name, closed or open', (
      tester,
    ) async {
      await pumpCard(tester, testNotice(link: link));
      expect(find.text('exam-routine.pdf'), findsOneWidget);

      await tester.tap(find.text('Exam routine published'));
      await tester.pumpAndSettle();
      expect(find.text(body), findsOneWidget);
      expect(find.text('exam-routine.pdf'), findsOneWidget);
    });

    testWidgets('a notice without a link shows no chip', (tester) async {
      await pumpCard(tester, testNotice());
      expect(find.byType(ActionChip), findsNothing);
    });

    testWidgets('tapping it opens the link and leaves the card closed', (
      tester,
    ) async {
      final opened = <Uri>[];
      await pumpCard(
        tester,
        testNotice(link: link),
        launcher: (link) async {
          opened.add(link);
          return true;
        },
      );

      await tester.tap(find.text('exam-routine.pdf'));
      await tester.pumpAndSettle();

      expect(opened, [link]);
      expect(find.text(body), findsNothing);
    });

    testWidgets('a notice already read sends no save when its link opens', (
      tester,
    ) async {
      final notice = testNotice(link: link, isRead: true);
      final repository = FakeNoticesRepository(feed: testFeed([notice]));
      await pumpCard(tester, notice, repository: repository);

      await tester.tap(find.text('exam-routine.pdf'));
      await tester.pumpAndSettle();

      expect(repository.markReadCalls, isEmpty);
    });

    testWidgets('says so when nothing on the phone can open the link', (
      tester,
    ) async {
      await pumpCard(
        tester,
        testNotice(link: link),
        launcher: (_) async => false,
      );

      await tester.tap(find.text('exam-routine.pdf'));
      await tester.pump();

      expect(find.text("Couldn't open the attachment"), findsOneWidget);
    });

    testWidgets('screen readers reach it apart from the notice', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpCard(tester, testNotice(link: link));

      expect(
        find.semantics.byLabel(RegExp('exam-routine.pdf')),
        findsOneWidget,
      );
      expect(
        find.semantics.byLabel(RegExp('^Unread')),
        findsOneWidget,
        reason: 'the notice is still its own node',
      );
      semantics.dispose();
    });

    testWidgets('a long file name fits a small phone at double text size', (
      tester,
    ) async {
      final longLink = Uri.parse(
        'https://example.com/notices/'
        'final-examination-routine-for-all-classes-and-sections-2026.pdf',
      );
      usePhoneScreen(tester);
      for (final locale in [AppLocales.english, AppLocales.bangla]) {
        await pumpCard(
          tester,
          testNotice(link: longLink),
          locale: locale,
          textScale: 2,
        );
        expect(tester.takeException(), isNull, reason: '$locale');
      }
    });
  });
}
