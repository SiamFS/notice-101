import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Flattens nested JSON into dotted keys, e.g. {"a": {"b": 1}} → {"a.b"}.
Set<String> _keys(Map<String, Object?> json, [String prefix = '']) {
  return {
    for (final MapEntry(:key, :value) in json.entries)
      if (value is Map<String, Object?>)
        ..._keys(value, '$prefix$key.')
      else
        '$prefix$key',
  };
}

Set<String> _load(String locale) {
  final file = File('assets/translations/$locale.json');
  return _keys(jsonDecode(file.readAsStringSync()) as Map<String, Object?>);
}

void main() {
  test('en.json and bn.json have exactly the same keys', () {
    final en = _load('en');
    final bn = _load('bn');

    expect(en.difference(bn), isEmpty, reason: 'Keys missing from bn.json');
    expect(bn.difference(en), isEmpty, reason: 'Keys missing from en.json');
  });
}
