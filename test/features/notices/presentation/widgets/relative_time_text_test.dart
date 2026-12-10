import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/features/notices/domain/relative_time.dart';
import 'package:notice_101/features/notices/presentation/widgets/relative_time_text.dart';

import '../../../../../testing/pump_app.dart';

void main() {
  setUpAll(setUpLocalization);

  final cases = <RelativeTime>[
    const RelativeTime.justNow(),
    const RelativeTime.minutesAgo(5),
    const RelativeTime.hoursAgo(2),
    const RelativeTime.yesterday(),
    const RelativeTime.onWeekday(DateTime.monday),
    const RelativeTime.onWeekday(DateTime.sunday),
    RelativeTime.onDate(DateTime(2026, 11, 28)),
  ];

  /// Renders every case in [locale] and returns the texts in order.
  Future<List<String>> render(WidgetTester tester, Locale locale) async {
    late List<String> texts;
    await pumpApp(
      tester,
      Builder(
        builder: (context) {
          texts = [for (final time in cases) relativeTimeText(context, time)];
          return const SizedBox.shrink();
        },
      ),
      locale: locale,
    );
    return texts;
  }

  testWidgets('English', (tester) async {
    expect(await render(tester, AppLocales.english), [
      'Just now',
      '5 min ago',
      '2 h ago',
      'Yesterday',
      'Mon',
      'Sun',
      'Nov 28',
    ]);
  });

  testWidgets('Bangla, with Bangla digits', (tester) async {
    expect(await render(tester, AppLocales.bangla), [
      'এইমাত্র',
      '৫ মিনিট আগে',
      '২ ঘণ্টা আগে',
      'গতকাল',
      'সোম',
      'রবি',
      '২৮ নভে',
    ]);
  });
}
