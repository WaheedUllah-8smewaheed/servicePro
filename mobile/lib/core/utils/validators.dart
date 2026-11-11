abstract final class Validators {
  static final RegExp _pkPhoneRegex =
      RegExp(r'^((\+92)|(0092)|(92)|0)?3\d{9}$');
  static final RegExp _cnicRegex = RegExp(r'^\d{5}-?\d{7}-?\d$');

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');
    if (!_pkPhoneRegex.hasMatch(cleaned)) {
      return 'Enter a valid Pakistani mobile number (e.g. 03001234567)';
    }
    return null;
  }

  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Verification code is required';
    }
    if (value.trim().length != 6 || int.tryParse(value.trim()) == null) {
      return 'Enter a valid 6-digit code';
    }
    return null;
  }

  static String? price(String? value, [String fieldName = 'Price']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final num = double.tryParse(value.trim());
    if (num == null || num <= 0) {
      return 'Enter a valid positive amount';
    }
    return null;
  }

  static String? cnic(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'CNIC number is required';
    }
    final cleaned = value.trim();
    if (!_cnicRegex.hasMatch(cleaned)) {
      return 'Enter a valid CNIC (e.g. 37405-1234567-1)';
    }
    return null;
  }
}
