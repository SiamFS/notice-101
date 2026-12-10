import 'package:intl/intl.dart';

/// Writes [value] in the digits of [languageCode]: "১২" in Bangla, "12" in
/// English. Used for the unread badge and relative times.
String localizedNumber(int value, String languageCode) =>
    NumberFormat.decimalPattern(languageCode).format(value);
