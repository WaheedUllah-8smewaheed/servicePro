import 'package:flutter/services.dart';

abstract final class Validators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _pkPhoneRegex =
      RegExp(r'^((\+92)|(0092)|(92)|0)?3\d{9}$');
  static final RegExp _cnicRegex = RegExp(r'^(?:\d{13}|\d{5}-\d{7}-\d)$');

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

  static String? email(
    String? value, {
    String requiredMessage = 'Email address is required',
    String invalidMessage = 'Enter a valid email address',
  }) {
    if (value == null || value.trim().isEmpty) {
      return requiredMessage;
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return invalidMessage;
    }
    return null;
  }

  static String? password(
    String? value, {
    String requiredMessage = 'Password is required',
    String tooShortMessage = 'Password must be at least 8 characters',
  }) {
    if (value == null || value.isEmpty) {
      return requiredMessage;
    }
    if (value.length < 8) {
      return tooShortMessage;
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

class CnicInputFormatter extends TextInputFormatter {
  const CnicInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limitedDigits = digits.length > 13 ? digits.substring(0, 13) : digits;
    final digitsBeforeCursor = newValue.text
        .substring(
            0, newValue.selection.extentOffset.clamp(0, newValue.text.length))
        .replaceAll(RegExp(r'\D'), '')
        .length
        .clamp(0, limitedDigits.length);

    final formatted = StringBuffer();
    var cursorOffset = 0;
    for (var index = 0; index < limitedDigits.length; index++) {
      if (index == 5 || index == 12) {
        formatted.write('-');
        if (index < digitsBeforeCursor) cursorOffset++;
      }
      formatted.write(limitedDigits[index]);
      if (index < digitsBeforeCursor) cursorOffset++;
    }

    return TextEditingValue(
      text: formatted.toString(),
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
}
