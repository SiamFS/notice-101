import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/models/notice_api_model.dart';
import 'package:notice_101/features/notices/data/models/notices_response_api_model.dart';
import 'package:notice_101/features/notices/domain/models/notice_category.dart';

Map<String, dynamic> _noticeJson({
  String category = 'exams',
  String publishedAt = '2026-12-10T09:45:00+06:00',
  Object? link,
}) => {
  'id': 'n_003',
  'category': category,
  'title_en': 'Exam reminder',
  'title_bn': 'পরীক্ষার অনুস্মারক',
  'body_en': 'Model Test 2 starts tomorrow at 10 AM.',
  'body_bn': 'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে।',
  'published_at': publishedAt,
  'is_read': false,
  'link': ?link,
};

void main() {
  test('maps every field from snake_case JSON to the domain model', () {
    final notice = NoticeApiModel.fromJson(_noticeJson()).toDomain();

    expect(notice.id, 'n_003');
    expect(notice.category, NoticeCategory.exams);
    expect(notice.titleEn, 'Exam reminder');
    expect(notice.titleBn, 'পরীক্ষার অনুস্মারক');
    expect(notice.bodyEn, 'Model Test 2 starts tomorrow at 10 AM.');
    expect(notice.bodyBn, 'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে।');
    expect(notice.publishedAt, DateTime.utc(2026, 12, 10, 3, 45));
    expect(notice.isRead, isFalse);
    expect(notice.link, isNull);
  });

  test('maps each category name', () {
    for (final category in NoticeCategory.values) {
      final apiModel = NoticeApiModel.fromJson(
        _noticeJson(category: category.name),
      );
      expect(apiModel.toDomain().category, category);
    }
  });

  test('an unknown category fails loudly instead of guessing', () {
    final apiModel = NoticeApiModel.fromJson(_noticeJson(category: 'sports'));
    expect(apiModel.toDomain, throwsArgumentError);
  });

  test('a malformed published_at is rejected', () {
    expect(
      () => NoticeApiModel.fromJson(_noticeJson(publishedAt: '09:45:00')),
      throwsFormatException,
    );
  });

  test('a link becomes a Uri', () {
    final notice = NoticeApiModel.fromJson(
      _noticeJson(link: 'https://example.com/a.pdf'),
    ).toDomain();
    expect(notice.link, Uri.parse('https://example.com/a.pdf'));
  });

  test('an empty or blank link becomes null', () {
    expect(
      NoticeApiModel.fromJson(_noticeJson(link: '')).toDomain().link,
      isNull,
    );
    expect(
      NoticeApiModel.fromJson(_noticeJson(link: '  ')).toDomain().link,
      isNull,
    );
  });

  test('an http link is kept, with spaces around it trimmed', () {
    final notice = NoticeApiModel.fromJson(
      _noticeJson(link: '  http://example.com/a.pdf '),
    ).toDomain();
    expect(notice.link, Uri.parse('http://example.com/a.pdf'));
  });

  test('a link that is not an absolute web address becomes null', () {
    // Each of these would make an attachment chip that can't open, or one
    // that runs something other than a web page.
    for (final link in [
      'exam-routine.pdf',
      '/notices/a.pdf',
      'javascript:alert(1)',
      'mailto:office@example.com',
      'file:///sdcard/a.pdf',
      'https://',
    ]) {
      expect(
        NoticeApiModel.fromJson(_noticeJson(link: link)).toDomain().link,
        isNull,
        reason: link,
      );
    }
  });

  test('a link that is not a valid URL becomes null', () {
    final notice = NoticeApiModel.fromJson(_noticeJson(link: 'http://[::1'))
        .toDomain();
    expect(notice.link, isNull);
  });

  test('the response maps server_time and the notices list', () {
    final feed = NoticesResponseApiModel.fromJson({
      'server_time': '2026-12-10T12:00:00+06:00',
      'notices': [_noticeJson()],
    }).toDomain();

    expect(feed.serverTime, DateTime.utc(2026, 12, 10, 6));
    expect(feed.notices.single.id, 'n_003');
  });

  test('an empty notices list is valid (the empty state)', () {
    final feed = NoticesResponseApiModel.fromJson({
      'server_time': '2026-12-10T12:00:00+06:00',
      'notices': <Object>[],
    }).toDomain();

    expect(feed.notices, isEmpty);
  });

  test('a missing required field is rejected', () {
    final json = _noticeJson()..remove('title_bn');
    expect(() => NoticeApiModel.fromJson(json), throwsA(isA<TypeError>()));
  });
}
