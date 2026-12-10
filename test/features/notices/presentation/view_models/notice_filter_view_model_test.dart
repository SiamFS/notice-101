import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/models/notice_category.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/view_models/expanded_notices_view_model.dart';
import 'package:notice_101/features/notices/presentation/view_models/notice_filter_view_model.dart';
import 'package:notice_101/features/notices/presentation/view_models/notice_read_view_model.dart';
import 'package:notice_101/features/notices/presentation/view_models/notices_view_model.dart';

import '../../../../../testing/fakes/fake_notices_repository.dart';

void main() {
  late FakeNoticesRepository repository;
  late ProviderContainer container;

  final examUnread = testNotice(id: 'a', category: NoticeCategory.exams);
  final classRead = testNotice(
    id: 'b',
    category: NoticeCategory.classes,
    isRead: true,
  );
  final generalUnread = testNotice(id: 'c', category: NoticeCategory.general);

  setUp(() {
    repository = FakeNoticesRepository(
      feed: testFeed([examUnread, classRead, generalUnread]),
    );
    container = ProviderContainer.test(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      retry: (retryCount, error) => null,
    );
  });

  /// Starts watching, as the list and the badge do.
  void start() {
    container.listen(visibleNoticesProvider, (_, _) {});
    container.listen(unreadCountProvider, (_, _) {});
  }

  Future<void> loaded() {
    start();
    return container.read(noticesViewModelProvider.future);
  }

  void select(NoticeFilter filter) =>
      container.read(noticeFilterViewModelProvider.notifier).select(filter);

  test('starts on All', () {
    expect(container.read(noticeFilterViewModelProvider), const AllFilter());
  });

  test('visible notices are null until the feed has loaded', () {
    repository.holdFetch = Completer<void>();
    start();
    expect(container.read(visibleNoticesProvider), isNull);
  });

  test('All shows every notice in feed order', () async {
    await loaded();
    expect(container.read(visibleNoticesProvider), [
      examUnread,
      classRead,
      generalUnread,
    ]);
  });

  test('Unread shows only unread notices', () async {
    await loaded();
    select(const UnreadFilter());
    expect(container.read(visibleNoticesProvider), [examUnread, generalUnread]);
  });

  test('a category shows only that category', () async {
    await loaded();
    select(const CategoryFilter(NoticeCategory.classes));
    expect(container.read(visibleNoticesProvider), [classRead]);
  });

  test('the unread count ignores the filter', () async {
    await loaded();
    select(const CategoryFilter(NoticeCategory.classes));
    expect(container.read(unreadCountProvider), 2);
  });

  test('Unread keeps an opened notice until it is closed', () async {
    await loaded();
    container.listen(expandedNoticesViewModelProvider, (_, _) {});
    select(const UnreadFilter());
    final read = container.read(noticeReadViewModelProvider.notifier);

    read.openOrClose('a');
    await pumpEventQueue();

    // Read now, but still on screen so it doesn't vanish under the finger.
    expect(container.read(visibleNoticesProvider)!.map((n) => n.id), [
      'a',
      'c',
    ]);
    expect(container.read(unreadCountProvider), 1);

    read.openOrClose('a');
    expect(container.read(visibleNoticesProvider)!.map((n) => n.id), ['c']);
  });

  test(
    'a notice opened under another filter is not kept under Unread',
    () async {
      await loaded();
      container.listen(expandedNoticesViewModelProvider, (_, _) {});
      final read = container.read(noticeReadViewModelProvider.notifier);
      read.openOrClose('a');
      await pumpEventQueue();

      select(const UnreadFilter());

      expect(container.read(visibleNoticesProvider)!.map((n) => n.id), ['c']);
      expect(container.read(expandedNoticesViewModelProvider), isEmpty);
    },
  );

  test('switching between other filters keeps notices open', () async {
    await loaded();
    container.listen(expandedNoticesViewModelProvider, (_, _) {});
    container.read(expandedNoticesViewModelProvider.notifier).toggle('b');

    select(const CategoryFilter(NoticeCategory.classes));
    select(const AllFilter());

    expect(container.read(expandedNoticesViewModelProvider), {'b'});
  });

  test('the unread count includes notices read on this phone', () async {
    await loaded();
    await container.read(noticeReadViewModelProvider.notifier).markRead('a');
    expect(container.read(unreadCountProvider), 1);
  });

  test('the unread count is 0 before the feed has loaded', () {
    repository.holdFetch = Completer<void>();
    start();
    expect(container.read(unreadCountProvider), 0);
  });

  test('filters with the same value are equal', () {
    expect(
      const CategoryFilter(NoticeCategory.exams),
      const CategoryFilter(NoticeCategory.exams),
    );
    expect(
      const CategoryFilter(NoticeCategory.exams),
      isNot(const CategoryFilter(NoticeCategory.classes)),
    );
  });
}
