import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('HARD RULE: Centralized colors enforcement test', () {
    final libDir = Directory('lib');
    expect(libDir.existsSync(), isTrue, reason: 'lib directory must exist');

    final dartFiles = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.endsWith('app_colors.dart'))
        .where((file) => !file.path.contains('app_localizations'))
        .toList();

    final violations = <String>[];

    final colorHexRegex = RegExp(r'Color\(0x[0-9a-fA-F]+');
    final materialColorsRegex = RegExp(r'\bColors\.[a-zA-Z]+');

    for (final file in dartFiles) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        // Ignore comments
        final trimmed = line.trim();
        if (trimmed.startsWith('//') || trimmed.startsWith('/*')) continue;

        if (colorHexRegex.hasMatch(line)) {
          violations.add('${file.path}:${i + 1} uses Color(0x...): "$trimmed"');
        }
        if (materialColorsRegex.hasMatch(line)) {
          violations.add('${file.path}:${i + 1} uses Colors.xxx: "$trimmed"');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Colors must ONLY be defined in lib/core/theme/app_colors.dart.\n'
          'Widgets must read colors from Theme.of(context).colorScheme or context.statusColors.\n'
          'Violations found:\n${violations.join('\n')}',
    );
  });
}
