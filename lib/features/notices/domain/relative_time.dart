import 'package:freezed_annotation/freezed_annotation.dart';

part 'relative_time.freezed.dart';

/// How long ago a notice was published, as a value the UI turns into
/// localized text ("2 h ago", "গতকাল"). Kept free of strings so the rules
/// can be tested without a locale.
@freezed
sealed class RelativeTime with _$RelativeTime {
  const RelativeTime._();

  /// Under a minute ago, or a time in the future (clock skew).
  const factory RelativeTime.justNow() = JustNow;

  const factory RelativeTime.minutesAgo(int minutes) = MinutesAgo;

  /// Earlier the same calendar day.
  const factory RelativeTime.hoursAgo(int hours) = HoursAgo;

  /// The previous calendar day, even if under 24 hours ago.
  const factory RelativeTime.yesterday() = Yesterday;

  /// 2 to 6 days ago. [weekday] uses `DateTime.monday` ... `sunday`.
  const factory RelativeTime.onWeekday(int weekday) = OnWeekday;

  /// A week or more ago. [date] is the local date at midnight.
  const factory RelativeTime.onDate(DateTime date) = OnDate;

  /// Ages are counted on the phone's local calendar, so "Yesterday" means
  /// the student's yesterday. A [published] time after [now] counts as just
  /// now rather than showing a negative age.
  factory RelativeTime.between({
    required DateTime published,
    required DateTime now,
  }) {
    final p = published.toLocal();
    final n = now.toLocal();
    final age = n.difference(p);

    if (age < const Duration(minutes: 1)) return const JustNow();
    if (age < const Duration(hours: 1)) return MinutesAgo(age.inMinutes);

    final daysAgo = _calendarDaysBetween(p, n);
    if (daysAgo == 0) return HoursAgo(age.inHours);
    if (daysAgo == 1) return const Yesterday();
    if (daysAgo < 7) return OnWeekday(p.weekday);
    return OnDate(DateTime(p.year, p.month, p.day));
  }

  /// Whole calendar days from [from] to [to]. Built from dates at midnight
  /// in UTC so a daylight-saving change can't turn a day into 23 hours.
  static int _calendarDaysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }
}
