import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'Clean Architecture: domain layer is pure Dart (no Flutter, Dio, or JSON)',
      () {
    final featuresDir = Directory('lib/features');
    expect(featuresDir.existsSync(), isTrue);

    final domainFiles = featuresDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where(
          (f) =>
              f.path.contains(
                  '${Platform.pathSeparator}domain${Platform.pathSeparator}') ||
              f.path.contains('/domain/'),
        )
        .toList();

    expect(domainFiles, isNotEmpty);

    final forbiddenPatterns = [
      'package:flutter/',
      'package:dio/',
      'dart:convert',
      'package:json_annotation/',
      'package:freezed_annotation/',
    ];

    final violations = <String>[];

    for (final file in domainFiles) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        for (final forbidden in forbiddenPatterns) {
          if (line.startsWith('import ') && line.contains(forbidden)) {
            violations.add('${file.path}:${i + 1} imports $forbidden');
          }
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Domain layer must remain pure Dart:\n${violations.join('\n')}',
    );
  });
}
