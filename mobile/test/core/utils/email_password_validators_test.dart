import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/utils/validators.dart';

void main() {
  test('email validation rejects missing and malformed addresses', () {
    expect(Validators.email('person@example.com'), isNull);
    expect(Validators.email('no-at-sign'), isNotNull);
    expect(Validators.email(''), isNotNull);
  });

  test('password validation enforces the server minimum length', () {
    expect(Validators.password('secure-passphrase'), isNull);
    expect(Validators.password('short'), isNotNull);
    expect(Validators.password(''), isNotNull);
  });
}
