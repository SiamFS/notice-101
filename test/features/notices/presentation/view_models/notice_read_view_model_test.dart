import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/failures.dart';
import 'package:notice_101/features/notices/domain/models/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/view_models/expanded_notices_view_model.dart';
import 'package:notice_101/features/notices/presentation/view_models/notice_filter_view_model.dart';
import 'package:notice_101/features/notices/presentation/view_models/notice_read_view_model.dart';
import 'package:notice_101/features/notices/presentation/view_models/notices_view_model.dart';

import '../../../../../testing/fakes/fake_notices_repository.dart';

void main() {
  late FakeNoticesRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeNoticesRepository(
      feed: testFeed([
        testNotice(id: 'a'),
        testNotice(id: 'b'),
        testNotice(id: 'c', isRead: true),
      ]),
    );
    container = ProviderContainer.test(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      retry: (retryCount, error) => null,
    );
  });

  /// Watches what the screen watches, then waits for the first load.
  Future<void> loaded() {
    container.listen(displayedNoticesProvider, (_, _) {});
    container.listen(unreadCountProvider, (_, _) {});
    container.listen(canMarkAllReadProvider, (_, _) {});
    container.listen(expandedNoticesViewModelProvider, (_, _) {});
    return container.read(noticesViewModelProvider.future);
  }

  NoticeReadViewModel viewModel() =>
      container.read(noticeReadViewModelProvider.notifier);

  NoticeReadState readState() => container.read(noticeReadViewModelProvider);

  Notice displayed(String id) => container
      .read(displayedNoticesProvider)!
      .singleWhere((notice) => notice.id == id);

  int unread() => container.read(unreadCountProvider);

  bool isExpanded(String id) =>
      container.read(expandedNoticesViewModelProvider).contains(id);

  /// Lets a held save finish and the command handle its result.
  Future<void> releaseSave(Completer<void> hold) async {
    hold.complete();
    await pumpEventQueue();
  }

  group('markRead', () {
    test('shows the notice read at once, before the save finishes', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();

      unawaited(viewModel().markRead('a'));

      expect(displayed('a').isRead, isTrue);
      expect(unread(), 1);
      expect(readState().pendingIds, {'a'});
      await releaseSave(hold);
    });

    test('keeps it read once the save succeeds', () async {
      await loaded();

      await viewModel().markRead('a');

      expect(repository.markReadCalls, ['a']);
      expect(displayed('a').isRead, isTrue);
      expect(readState().pendingIds, isEmpty);
      expect(readState().event, isNull);
    });

    test('rolls back, closes the card and reports a failed save', () async {
      await loaded();
      container.read(expandedNoticesViewModelProvider.notifier).toggle('a');
      repository.failNextSave = const NetworkFailure();

      await viewModel().markRead('a');

      expect(displayed('a').isRead, isFalse);
      expect(unread(), 2);
      expect(isExpanded('a'), isFalse);
      expect(readState().pendingIds, isEmpty);
      expect(
        readState().event,
        isA<MarkReadFailed>().having((f) => f.id, 'id', 'a'),
      );
    });

    test('a double tap sends one request', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();

      unawaited(viewModel().markRead('a'));
      unawaited(viewModel().markRead('a'));
      await releaseSave(hold);

      expect(repository.markReadCalls, ['a']);
    });

    test('a notice that is already read sends no request', () async {
      await loaded();

      await viewModel().markRead('c');

      expect(repository.markReadCalls, isEmpty);
    });

    test('an unknown notice sends no request', () async {
      await loaded();

      await viewModel().markRead('missing');

      expect(repository.markReadCalls, isEmpty);
    });

    test('Retry after a failure marks it read', () async {
      await loaded();
      repository.failNextSave = const ServerFailure(500);
      await viewModel().markRead('a');

      await viewModel().markRead('a');

      expect(repository.markReadCalls, ['a', 'a']);
      expect(displayed('a').isRead, isTrue);
    });

    test('one failed save rolls back only its own notice', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      unawaited(viewModel().markRead('a'));
      unawaited(viewModel().markRead('b'));
      repository.failNextSave = const NetworkFailure();

      await releaseSave(hold);

      // The fake fails whichever save resumes first: 'a'.
      expect(displayed('a').isRead, isFalse);
      expect(displayed('b').isRead, isTrue);
      expect(readState().pendingIds, isEmpty);
    });

    test('each failure is a new event, even for the same notice', () async {
      await loaded();
      final events = <NoticeReadEvent?>[];
      container.listen(
        noticeReadViewModelProvider.select((state) => state.event),
        (_, next) => events.add(next),
      );

      repository.failNextSave = const NetworkFailure();
      await viewModel().markRead('a');
      repository.failNextSave = const NetworkFailure();
      await viewModel().markRead('a');

      expect(events, hasLength(2));
      expect(identical(events[0], events[1]), isFalse);
    });

    test('a refresh during the save keeps the notice read', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      unawaited(viewModel().markRead('a'));

      // The server hasn't saved yet, so the new feed still says unread.
      await container.read(noticesViewModelProvider.notifier).refresh();

      expect(displayed('a').isRead, isTrue);
      expect(unread(), 1);
      await releaseSave(hold);
      expect(displayed('a').isRead, isTrue);
    });

    test('a failure after a refresh still rolls back', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      unawaited(viewModel().markRead('a'));
      await container.read(noticesViewModelProvider.notifier).refresh();
      repository.failNextSave = const NetworkFailure();

      await releaseSave(hold);

      expect(displayed('a').isRead, isFalse);
      expect(readState().event, isA<MarkReadFailed>());
    });

    test('finishing after the app is gone does not throw', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      final save = viewModel().markRead('a');

      container.dispose();
      hold.complete();

      await expectLater(save, completes);
    });
  });

  group('openOrClose', () {
    test('opening an unread notice marks it read', () async {
      await loaded();

      viewModel().openOrClose('a');
      await pumpEventQueue();

      expect(isExpanded('a'), isTrue);
      expect(repository.markReadCalls, ['a']);
    });

    test('closing a notice sends no request', () async {
      await loaded();
      viewModel().openOrClose('a');
      await pumpEventQueue();

      viewModel().openOrClose('a');
      await pumpEventQueue();

      expect(isExpanded('a'), isFalse);
      expect(repository.markReadCalls, ['a']);
    });
  });

  group('markAllRead', () {
    test('shows every notice read at once', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();

      unawaited(viewModel().markAllRead());

      expect(unread(), 0);
      expect(container.read(canMarkAllReadProvider), isFalse);
      await releaseSave(hold);
    });

    test('saves every notice in the feed', () async {
      await loaded();

      await viewModel().markAllRead();

      expect(repository.markAllReadCalls, [
        ['a', 'b', 'c'],
      ]);
      expect(unread(), 0);
      expect(readState().pendingIds, isEmpty);
    });

    test('a failure restores every notice it changed', () async {
      await loaded();
      container.read(expandedNoticesViewModelProvider.notifier)
        ..toggle('a')
        ..toggle('c');
      repository.failNextSave = const NetworkFailure();

      await viewModel().markAllRead();

      expect(displayed('a').isRead, isFalse);
      expect(displayed('b').isRead, isFalse);
      expect(displayed('c').isRead, isTrue);
      expect(isExpanded('a'), isFalse, reason: 'restored, so closed');
      expect(isExpanded('c'), isTrue, reason: 'was already read');
      expect(readState().event, isA<MarkAllReadFailed>());
      expect(container.read(canMarkAllReadProvider), isTrue);
    });

    test('a double tap sends one request', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();

      unawaited(viewModel().markAllRead());
      unawaited(viewModel().markAllRead());
      await releaseSave(hold);

      expect(repository.markAllReadCalls, hasLength(1));
    });

    test('does nothing while a single save is in flight', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      unawaited(viewModel().markRead('a'));

      expect(container.read(canMarkAllReadProvider), isFalse);
      await viewModel().markAllRead();

      expect(repository.markAllReadCalls, isEmpty);
      await releaseSave(hold);
      expect(container.read(canMarkAllReadProvider), isTrue);
    });

    test('a card tapped during mark all sends no request', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      unawaited(viewModel().markAllRead());

      viewModel().openOrClose('a');

      expect(isExpanded('a'), isTrue);
      expect(repository.markReadCalls, isEmpty);
      await releaseSave(hold);
    });

    test('is unavailable when nothing is unread', () async {
      repository.feed = testFeed([testNotice(id: 'a', isRead: true)]);
      await loaded();

      expect(container.read(canMarkAllReadProvider), isFalse);
      await viewModel().markAllRead();
      expect(repository.markAllReadCalls, isEmpty);
    });

    test('is unavailable before the feed has loaded', () async {
      repository.holdFetch = Completer<void>();
      container.listen(canMarkAllReadProvider, (_, _) {});

      expect(container.read(canMarkAllReadProvider), isFalse);
      await viewModel().markAllRead();
      expect(repository.markAllReadCalls, isEmpty);
    });
  });

  group('markUnread', () {
    test('shows the notice unread at once and closes its card', () async {
      await loaded();
      container.read(expandedNoticesViewModelProvider.notifier).toggle('c');
      final hold = repository.holdSave = Completer<void>();

      unawaited(viewModel().markUnread('c'));

      expect(displayed('c').isRead, isFalse);
      expect(unread(), 3);
      expect(isExpanded('c'), isFalse, reason: 'unread reads as closed');
      expect(readState().pendingIds, {'c'});
      await releaseSave(hold);
    });

    test('keeps it unread once the save succeeds', () async {
      await loaded();

      await viewModel().markUnread('c');

      expect(repository.markUnreadCalls, ['c']);
      expect(displayed('c').isRead, isFalse);
      expect(readState().pendingIds, isEmpty);
      expect(readState().event, isNull);
    });

    test('rolls back and reports a failed save', () async {
      await loaded();
      repository.failNextSave = const NetworkFailure();

      await viewModel().markUnread('c');

      expect(displayed('c').isRead, isTrue);
      expect(unread(), 2);
      expect(
        readState().event,
        isA<MarkUnreadFailed>().having((e) => e.id, 'id', 'c'),
      );
    });

    test('a rollback restores what this phone had before', () async {
      await loaded();
      await viewModel().markRead('a');
      repository.failNextSave = const NetworkFailure();

      await viewModel().markUnread('a');

      expect(displayed('a').isRead, isTrue, reason: 'read here before');
    });

    test('a notice that is already unread sends no request', () async {
      await loaded();

      await viewModel().markUnread('a');

      expect(repository.markUnreadCalls, isEmpty);
    });

    test('an unknown notice sends no request', () async {
      await loaded();

      await viewModel().markUnread('missing');

      expect(repository.markUnreadCalls, isEmpty);
    });

    test('a double call sends one request', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();

      unawaited(viewModel().markUnread('c'));
      unawaited(viewModel().markUnread('c'));
      await releaseSave(hold);

      expect(repository.markUnreadCalls, ['c']);
    });

    test('a refresh during the save keeps the notice unread', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      unawaited(viewModel().markUnread('c'));

      // The server hasn't saved yet, so the new feed still says read.
      await container.read(noticesViewModelProvider.notifier).refresh();

      expect(displayed('c').isRead, isFalse);
      await releaseSave(hold);
      expect(displayed('c').isRead, isFalse);
    });

    test('under Unread, a card opened there stays listed', () async {
      await loaded();
      container.listen(visibleNoticesProvider, (_, _) {});
      container
          .read(noticeFilterViewModelProvider.notifier)
          .select(const UnreadFilter());
      viewModel().openOrClose('a');
      await pumpEventQueue();

      await viewModel().markUnread('a');

      final visible = container.read(visibleNoticesProvider)!;
      expect(visible.map((notice) => notice.id), contains('a'));
      expect(displayed('a').isRead, isFalse);
    });
  });

  group('swipe', () {
    test('an unread notice becomes read, and Undo is offered only once the '
        'save succeeds', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();

      unawaited(viewModel().swipe('a'));

      expect(displayed('a').isRead, isTrue);
      expect(readState().event, isNull, reason: 'not saved yet');
      await releaseSave(hold);
      expect(repository.markReadCalls, ['a']);
      expect(
        readState().event,
        isA<SwipeSaved>()
            .having((e) => e.id, 'id', 'a')
            .having((e) => e.isRead, 'isRead', isTrue),
      );
    });

    test('a read notice becomes unread', () async {
      await loaded();

      await viewModel().swipe('c');

      expect(repository.markUnreadCalls, ['c']);
      expect(displayed('c').isRead, isFalse);
      expect(
        readState().event,
        isA<SwipeSaved>()
            .having((e) => e.id, 'id', 'c')
            .having((e) => e.isRead, 'isRead', isFalse),
      );
    });

    test('a failed swipe rolls back and offers Retry, not Undo', () async {
      await loaded();
      repository.failNextSave = const NetworkFailure();

      await viewModel().swipe('c');

      expect(displayed('c').isRead, isTrue);
      expect(readState().event, isA<MarkUnreadFailed>());
    });

    test('Undo saves the opposite again', () async {
      await loaded();
      await viewModel().swipe('a');

      await viewModel().markUnread('a');

      expect(repository.markUnreadCalls, ['a']);
      expect(displayed('a').isRead, isFalse);
    });

    test(
      'Undo after a refresh already showed the change sends nothing',
      () async {
        await loaded();
        await viewModel().swipe('a');
        await viewModel().markRead('a');

        expect(repository.markReadCalls, ['a'], reason: 'only the swipe');
      },
    );

    test('swiping a notice that is saving sends nothing', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      unawaited(viewModel().markRead('a'));

      await viewModel().swipe('a');

      expect(repository.markUnreadCalls, isEmpty);
      expect(displayed('a').isRead, isTrue);
      await releaseSave(hold);
      expect(repository.markReadCalls, ['a']);
    });

    test('swiping during mark all sends nothing', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      unawaited(viewModel().markAllRead());

      await viewModel().swipe('a');

      expect(repository.markUnreadCalls, isEmpty);
      expect(repository.markReadCalls, isEmpty);
      await releaseSave(hold);
    });

    test('an unknown notice sends nothing', () async {
      await loaded();

      await viewModel().swipe('missing');

      expect(repository.markReadCalls, isEmpty);
      expect(repository.markUnreadCalls, isEmpty);
      expect(readState().event, isNull);
    });

    test('mark all read after a swipe to unread includes that notice, and '
        'its failure puts it back to unread', () async {
      await loaded();
      await viewModel().swipe('c');
      repository.failNextSave = const NetworkFailure();

      await viewModel().markAllRead();

      expect(displayed('c').isRead, isFalse);
      expect(readState().event, isA<MarkAllReadFailed>());

      await viewModel().markAllRead();
      expect(unread(), 0);
    });

    test('finishing after the app is gone does not throw', () async {
      await loaded();
      final hold = repository.holdSave = Completer<void>();
      final swipe = viewModel().swipe('a');

      container.dispose();
      hold.complete();

      await expectLater(swipe, completes);
    });
  });
}
