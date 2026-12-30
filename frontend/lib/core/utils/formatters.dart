import 'package:intl/intl.dart';

abstract final class Formatters {
  static final NumberFormat _currencyFormat = NumberFormat('#,##0', 'en_US');
  static final DateFormat _dateTimeFormat = DateFormat('MMM d, yyyy h:mm a');
  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');

  static String pkr(dynamic amount) {
    if (amount == null) return 'Rs. 0';
    if (amount is num) {
      return 'Rs. ${_currencyFormat.format(amount)}';
    }
    final parsed = double.tryParse(amount.toString()) ?? 0;
    return 'Rs. ${_currencyFormat.format(parsed)}';
  }

  static String dateTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    return _dateTimeFormat.format(dateTime.toLocal());
  }

  static String date(DateTime? dateTime) {
    if (dateTime == null) return '';
    return _dateFormat.format(dateTime.toLocal());
  }

  static String timeAgo(DateTime? dateTime) {
    if (dateTime == null) return '';
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins min${mins > 1 ? 's' : ''} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours hr${hours > 1 ? 's' : ''} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days day${days > 1 ? 's' : ''} ago';
    } else {
      return _dateFormat.format(dateTime);
    }
  }

  static String phone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length == 11 && cleaned.startsWith('03')) {
      // 0300-1234567
      return '${cleaned.substring(0, 4)}-${cleaned.substring(4)}';
    }
    return phone;
  }
}
