import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the shipped mock file itself, so a bad edit to the JSON fails CI
/// instead of failing on a reviewer's phone.
void main() {
  final json = jsonDecode(
    File('assets/mock/notices.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final notices = (json['notices']! as List).cast<Map<String, Object?>>();
  final serverTime = DateTime.parse(json['server_time']! as String);

  test('has exactly 12 notices with unique ids', () {
    expect(notices, hasLength(12));
    expect(notices.map((n) => n['id']).toSet(), hasLength(12));
  });

  test('keeps the five notices from the brief', () {
    expect(notices.take(5).map((n) => n['id']), [
      'n_001',
      'n_002',
      'n_003',
      'n_004',
      'n_005',
    ]);
  });

  test('uses every category', () {
    expect(notices.map((n) => n['category']).toSet(), {
      'classes',
      'exams',
      'general',
    });
  });

  test('has both read and unread notices', () {
    expect(notices.where((n) => n['is_read'] == false), isNotEmpty);
    expect(notices.where((n) => n['is_read'] == true), isNotEmpty);
  });

  test('every published_at is a full date-time, not after server_time', () {
    for (final n in notices) {
      final published = DateTime.parse(n['published_at']! as String);
      expect(published.isAfter(serverTime), isFalse, reason: '${n['id']}');
    }
  });

  test('English fields are filled in', () {
    for (final n in notices) {
      expect((n['title_en']! as String).trim(), isNotEmpty);
      expect((n['body_en']! as String).trim(), isNotEmpty);
    }
  });

  test('Bangla fields are filled in and contain no Latin letters', () {
    final latin = RegExp('[A-Za-z]');
    final bangla = RegExp('[ঀ-৿]');
    for (final n in notices) {
      for (final key in ['title_bn', 'body_bn']) {
        final text = n[key]! as String;
        expect(text, matches(bangla), reason: '${n['id']} $key');
        expect(text, isNot(matches(latin)), reason: '${n['id']} $key');
      }
    }
  });

  test('links, where present, are absolute https URLs', () {
    final links = notices.map((n) => n['link']).whereType<String>();
    expect(links, isNotEmpty, reason: 'needed for the attachment-chip bonus');
    for (final link in links) {
      final uri = Uri.parse(link);
      expect(uri.isScheme('https'), isTrue, reason: link);
      expect(uri.host, isNotEmpty, reason: link);
    }
  });

  test('every attachment link has its PDF in the repository, and no PDF is '
      'left over', () {
    const folder = 'assets/mock/attachments';
    const page = 'https://github.com/SiamFS/notice-101/blob/main/$folder/';
    final links = notices.map((n) => n['link']).whereType<String>().toSet();
    final files = Directory(folder).listSync().whereType<File>();

    expect(links, {
      for (final file in files) '$page${file.uri.pathSegments.last}',
    });
    for (final file in files) {
      final start = String.fromCharCodes(file.readAsBytesSync().take(5));
      expect(start, '%PDF-', reason: file.path);
    }
  });
}
