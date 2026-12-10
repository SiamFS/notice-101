import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/models/notice_category.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/view_models/notice_filter_view_model.dart';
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
