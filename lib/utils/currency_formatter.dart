import 'package:intl/intl.dart';

/// Formats monetary amounts and dates consistently across the app.
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _inrFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final DateFormat _shortDate = DateFormat('dd MMM yyyy');
  static final DateFormat _monthDay = DateFormat('dd MMM');

  /// Formats an amount as INR currency (e.g. `₹1,250.00`).
  static String currency(double amount) => _inrFormatter.format(amount);

  /// Formats a date as `30 Dec 2026`.
  static String date(DateTime date) => _shortDate.format(date);

  /// Returns a friendly relative label for recent dates, or `dd MMM yyyy`.
  static String friendlyDate(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;

    if (diffDays == 0) {
      return 'Today, ${_monthDay.format(date)}';
    }
    if (diffDays == 1) {
      return 'Yesterday, ${_monthDay.format(date)}';
    }
    return _shortDate.format(date);
  }
}
