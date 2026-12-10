import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/models/notice.dart';
import 'package:notice_101/features/notices/domain/models/notice_category.dart';

void main() {
  final notice = Notice(
    id: 'n_001',
    category: NoticeCategory.classes,
    titleEn: 'Class rescheduled',
    titleBn: 'ক্লাসের সময় পরিবর্তন',
    bodyEn: "Tomorrow's Math class moves from 4 PM to 5 PM.",
    bodyBn: 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
    publishedAt: DateTime.utc(2026, 12, 10, 3, 45),
    isRead: false,
  );

  group('Notice text by language', () {
    test('Bangla picks the _bn fields', () {
      expect(notice.title('bn'), 'ক্লাসের সময় পরিবর্তন');
      expect(
        notice.body('bn'),
        'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      );
    });

    test('English picks the _en fields', () {
      expect(notice.title('en'), 'Class rescheduled');
      expect(
        notice.body('en'),
        "Tomorrow's Math class moves from 4 PM to 5 PM.",
      );
    });

    test('any other language falls back to English', () {
      expect(notice.title('fr'), 'Class rescheduled');
      expect(
        notice.body('fr'),
        "Tomorrow's Math class moves from 4 PM to 5 PM.",
      );
    });
  });

  test('link is optional and defaults to null', () {
    expect(notice.link, isNull);
  });

  group('attachmentName', () {
    String? nameOf(String link) =>
        notice.copyWith(link: Uri.parse(link)).attachmentName;

    test('is null without a link', () {
      expect(notice.attachmentName, isNull);
    });

    test('is the file name at the end of the link, decoded', () {
      expect(
        nameOf('https://example.com/notices/exam-routine.pdf'),
        'exam-routine.pdf',
      );
      expect(
        nameOf('https://example.com/files/Model%20Test.pdf'),
        'Model Test.pdf',
      );
    });

    test('ignores a trailing slash and the query', () {
      expect(nameOf('https://example.com/notices/routine/?v=2'), 'routine');
    });

    test('falls back to the host when the link has no path', () {
      expect(nameOf('https://example.com'), 'example.com');
      expect(nameOf('https://example.com/'), 'example.com');
    });
  });

  test('copyWith changes only the read flag', () {
    final read = notice.copyWith(isRead: true);

    expect(read.isRead, isTrue);
    expect(read.copyWith(isRead: false), notice);
  });
}
