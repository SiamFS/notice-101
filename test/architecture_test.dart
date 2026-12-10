import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Layer rules, checked in CI so they can't quietly break: screens never
/// import the data layer, domain stays plain Dart, and only the app's wiring
/// reaches into data/.
void main() {
  final importLine = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

  /// Every import in [folder] as (file, import), generated files skipped.
  List<(String, String)> importsIn(String folder) {
    final dir = Directory(folder);
    if (!dir.existsSync()) return [];
    return [
      for (final file in dir.listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') &&
            !file.path.endsWith('.g.dart') &&
            !file.path.endsWith('.freezed.dart'))
          for (final line in file.readAsLinesSync())
            if (importLine.firstMatch(line) case final match?)
              (file.path, match.group(1)!),
    ];
  }

  final features = Directory('lib/features')
      .listSync()
      .whereType<Directory>()
      .map((d) => d.path)
      .toList();

  test('presentation never imports the data layer', () {
    for (final feature in features) {
      final bad = importsIn('$feature/presentation')
          .where((entry) => entry.$2.contains('/data/'))
          .toList();
      expect(bad, isEmpty);
    }
  });

  test('domain imports no Flutter UI, Dio or storage packages', () {
    const forbidden = [
      'package:flutter/',
      'package:material_ui/',
      'package:dio/',
      'package:shared_preferences/',
      'package:connectivity_plus/',
    ];
    for (final feature in features) {
      final bad = importsIn('$feature/domain')
          .where((entry) => forbidden.any(entry.$2.startsWith))
          .toList();
      expect(bad, isEmpty);
    }
  });

  test('domain imports Riverpod only in the repository contract', () {
    for (final feature in features) {
      final bad = importsIn('$feature/domain')
          .where((entry) => entry.$2.contains('riverpod'))
          .where(
            (entry) => !entry.$1
                .replaceAll(r'\', '/')
                .endsWith('domain/repositories/notices_repository.dart'),
          )
          .toList();
      expect(bad, isEmpty);
    }
  });

  test('domain and data never import presentation', () {
    for (final feature in features) {
      for (final layer in ['domain', 'data']) {
        final bad = importsIn('$feature/$layer')
            .where((entry) => entry.$2.contains('/presentation/'))
            .toList();
        expect(bad, isEmpty);
      }
    }
  });

  test('only config/dependencies.dart wires in the data layer', () {
    final outsideData = [
      ...importsIn('lib/app'),
      ...importsIn('lib/routing'),
      ...importsIn('lib/core'),
      for (final file in ['lib/main.dart'])
        for (final line in File(file).readAsLinesSync())
          if (importLine.firstMatch(line) case final match?)
            (file, match.group(1)!),
    ];
    final bad = outsideData
        .where((entry) => entry.$2.contains('/data/'))
        .toList();
    expect(bad, isEmpty);
  });

  test('core never imports a feature', () {
    final bad = importsIn('lib/core')
        .where((entry) => entry.$2.contains('features/'))
        .toList();
    expect(bad, isEmpty);
  });
}
