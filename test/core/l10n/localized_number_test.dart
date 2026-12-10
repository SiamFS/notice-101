import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/l10n/localized_number.dart';

void main() {
  test('Bangla uses Bangla digits', () {
    expect(localizedNumber(0, 'bn'), '০');
    expect(localizedNumber(5, 'bn'), '৫');
    expect(localizedNumber(12, 'bn'), '১২');
  });

  test('English uses Western digits', () {
    expect(localizedNumber(0, 'en'), '0');
    expect(localizedNumber(12, 'en'), '12');
  });
}
