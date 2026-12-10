import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/localized_number.dart';
import '../../domain/relative_time.dart';

/// "2 h ago", "গতকাল", "Mon": a [RelativeTime] in the current language,
/// with Bangla digits in Bangla.
///
/// Weekdays and dates come from intl, which material_ui's localizations
/// have already loaded for both languages by the time any card builds.
String relativeTimeText(BuildContext context, RelativeTime time) {
  final languageCode = context.locale.languageCode;
  String number(int value) => localizedNumber(value, languageCode);

  return switch (time) {
    JustNow() => context.tr('time.justNow'),
    MinutesAgo(:final minutes) => context.tr(
      'time.minutesAgo',
      namedArgs: {'n': number(minutes)},
    ),
    HoursAgo(:final hours) => context.tr(
      'time.hoursAgo',
      namedArgs: {'n': number(hours)},
    ),
    Yesterday() => context.tr('time.yesterday'),
    // 1 January 2024 was a Monday, so day N of that month is weekday N.
    OnWeekday(:final weekday) => DateFormat.E(
      languageCode,
    ).format(DateTime(2024, 1, weekday)),
    OnDate(:final date) => DateFormat.MMMd(languageCode).format(date),
  };
}
