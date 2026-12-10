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
  );
}

NoticeFeed testFeed(List<Notice> notices) =>
    NoticeFeed(serverTime: testServerTime, notices: notices);

/// A hand-written stand-in for the real repository.
///
/// Set [failNextFetch] to make one fetch fail, or [holdFetch] to keep a fetch
/// pending until the test completes it, so loading states can be checked
/// without real waits.
class FakeNoticesRepository implements NoticesRepository {
  FakeNoticesRepository({NoticeFeed? feed}) : feed = feed ?? testFeed([]);

  NoticeFeed feed;
  Failure? failNextFetch;
  Completer<void>? holdFetch;
  int fetchCount = 0;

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

  // Saving read state isn't exercised by these tests yet.
  @override
  Future<void> markRead(String id) => throw UnimplementedError();

  @override
  Future<void> markAllRead(Iterable<String> ids) => throw UnimplementedError();
}
