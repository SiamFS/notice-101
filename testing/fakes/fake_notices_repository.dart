import 'dart:async';

import 'package:notice_101/features/notices/domain/failures.dart';
import 'package:notice_101/features/notices/domain/models/notice.dart';
import 'package:notice_101/features/notices/domain/models/notice_category.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';

/// The server clock every test feed uses: 12:00 in Dhaka.
final testServerTime = DateTime.utc(2026, 12, 10, 6);

/// A notice with sensible defaults, so a test only names what it checks.
Notice testNotice({
  String id = 'n_001',
  NoticeCategory category = NoticeCategory.exams,
  String titleEn = 'Exam routine published',
  String titleBn = 'পরীক্ষার রুটিন প্রকাশিত',
  String bodyEn = 'The routine for the final exams is out.',
  String bodyBn = 'ফাইনাল পরীক্ষার রুটিন প্রকাশ করা হয়েছে।',
  Duration age = const Duration(hours: 2),
  bool isRead = false,
  Uri? link,
}) {
  return Notice(
    id: id,
    category: category,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: testServerTime.subtract(age),
    isRead: isRead,
    link: link,
  );
}

NoticeFeed testFeed(List<Notice> notices) =>
    NoticeFeed(serverTime: testServerTime, notices: notices);

/// A hand-written stand-in for the real repository.
///
/// Set [failNextFetch] or [failNextSave] to make one call fail, or
/// [holdFetch] / [holdSave] to keep calls pending until the test completes
/// them, so loading and in-flight states can be checked without real waits.
///
/// A successful save changes [feed], as the real server would, so the next
/// fetch returns the new read state.
class FakeNoticesRepository implements NoticesRepository {
  FakeNoticesRepository({NoticeFeed? feed}) : feed = feed ?? testFeed([]);

  NoticeFeed feed;
  Failure? failNextFetch;
  Completer<void>? holdFetch;
  int fetchCount = 0;

  Failure? failNextSave;
  Completer<void>? holdSave;
  final markReadCalls = <String>[];
  final markUnreadCalls = <String>[];
  final markAllReadCalls = <List<String>>[];

  @override
  Future<NoticeFeed> fetchNotices() async {
    fetchCount++;
    final hold = holdFetch;
    if (hold != null) await hold.future;
    final failure = failNextFetch;
    if (failure != null) {
      failNextFetch = null;
      throw failure;
    }
    return feed;
  }

  @override
  Future<void> markRead(String id) async {
    markReadCalls.add(id);
    await _save((notice) => notice.id == id);
  }

  @override
  Future<void> markUnread(String id) async {
    markUnreadCalls.add(id);
    await _save((notice) => notice.id == id, isRead: false);
  }

  @override
  Future<void> markAllRead(Iterable<String> ids) async {
    markAllReadCalls.add(ids.toList());
    await _save((_) => true);
  }

  Future<void> _save(
    bool Function(Notice notice) marks, {
    bool isRead = true,
  }) async {
    final hold = holdSave;
    if (hold != null) await hold.future;
    final failure = failNextSave;
    if (failure != null) {
      failNextSave = null;
      throw failure;
    }
    feed = feed.copyWith(
      notices: [
        for (final notice in feed.notices)
          marks(notice) ? notice.copyWith(isRead: isRead) : notice,
      ],
    );
  }
}
