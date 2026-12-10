import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/relative_time.dart';

void main() {
  // Local times, so the tests don't depend on the machine's time zone.
  // 2026-12-10 is a Thursday.
  final now = DateTime(2026, 12, 10, 12);

  RelativeTime at(DateTime published) =>
      RelativeTime.between(published: published, now: now);

  test('less than a minute ago is "just now"', () {
    expect(at(now.subtract(const Duration(seconds: 59))), const JustNow());
    expect(at(now), const JustNow());
  });

  test('a time after "now" (clock skew) is "just now", never negative', () {
    expect(at(now.add(const Duration(minutes: 3))), const JustNow());
  });

  test('under an hour counts whole minutes', () {
    expect(at(now.subtract(const Duration(minutes: 1))), const MinutesAgo(1));
    expect(
      at(now.subtract(const Duration(minutes: 59, seconds: 59))),
      const MinutesAgo(59),
    );
  });

  test('earlier the same day counts whole hours', () {
    expect(at(now.subtract(const Duration(hours: 1))), const HoursAgo(1));
    expect(at(DateTime(2026, 12, 10, 9, 45)), const HoursAgo(2));
    expect(at(DateTime(2026, 12, 10)), const HoursAgo(12));
  });

  test('the previous calendar day is "yesterday", even if under 24 h ago', () {
    expect(at(DateTime(2026, 12, 9, 16)), const Yesterday());
    expect(at(DateTime(2026, 12, 9, 23, 59)), const Yesterday());
    expect(at(DateTime(2026, 12, 9)), const Yesterday());
  });

  test('just after midnight, a notice from 23:30 is "yesterday"', () {
    final justAfterMidnight = DateTime(2026, 12, 10, 0, 30);
    expect(
      RelativeTime.between(
        published: DateTime(2026, 12, 9, 23, 30),
        now: justAfterMidnight,
      ),
      const Yesterday(),
    );
  });

  test('2 to 6 days ago shows the weekday', () {
    expect(at(DateTime(2026, 12, 8, 19)), const OnWeekday(DateTime.tuesday));
    expect(at(DateTime(2026, 12, 7, 11, 59)), const OnWeekday(DateTime.monday));
    expect(at(DateTime(2026, 12, 4, 13)), const OnWeekday(DateTime.friday));
  });

  test('7 or more days ago shows the date', () {
    expect(at(DateTime(2026, 12, 3, 8)), OnDate(DateTime(2026, 12, 3)));
    expect(at(DateTime(2026, 11, 28, 10)), OnDate(DateTime(2026, 11, 28)));
  });

  test('UTC inputs are compared on the local calendar', () {
    final published = DateTime(2026, 12, 9, 16).toUtc();
    expect(
      RelativeTime.between(published: published, now: now.toUtc()),
      const Yesterday(),
    );
  });
}
