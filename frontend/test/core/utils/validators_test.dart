import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/utils/validators.dart';

void main() {
  group('Email and password validation', () {
    test('accepts a valid email and rejects malformed addresses', () {
      expect(Validators.email('person@example.com'), isNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('requires a password of at least eight characters', () {
      expect(Validators.password('long-enough-password'), isNull);
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password(''), isNotNull);
    });
  });

  group('CNIC validation and formatting', () {
    const formatter = CnicInputFormatter();

    test('adds CNIC separators as digits are entered', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: '374051',
          selection: TextSelection.collapsed(offset: 6),
        ),
      );

      expect(result.text, '37405-1');
      expect(result.selection.extentOffset, 7);
    });

    test('limits input to 13 digits and formats a pasted CNIC', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: '374051234567199',
          selection: TextSelection.collapsed(offset: 15),
        ),
      );

      expect(result.text, '37405-1234567-1');
      expect(result.selection.extentOffset, 15);
    });

    test('requires exactly 13 digits in the supported format', () {
      expect(Validators.cnic('37405-1234567-1'), isNull);
      expect(Validators.cnic('3740512345671'), isNull);
      expect(Validators.cnic(''), isNotNull);
      expect(Validators.cnic('37405-123-4567-1'), isNotNull);
    });
  });
}
