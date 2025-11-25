import 'package:intl/intl.dart';

/// Formatters for displaying data
class Formatters {
  Formatters._();

  static final _currencyFormat = NumberFormat.currency(
    locale: 'pl_PL',
    symbol: 'zł',
    decimalDigits: 2,
  );

  static final _dateFormat = DateFormat('dd.MM.yyyy', 'pl_PL');
  static final _dateTimeFormat = DateFormat('dd.MM.yyyy HH:mm', 'pl_PL');

  /// Format amount as currency (e.g., "1 230,00 zł")
  static String currency(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Format date (e.g., "25.11.2025")
  static String date(DateTime date) {
    return _dateFormat.format(date);
  }

  /// Format date and time (e.g., "25.11.2025 16:30")
  static String dateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }

  /// Format VAT rate as percentage (e.g., "23%")
  static String vatRate(double rate) {
    final percentage = (rate * 100).toInt();
    return '$percentage%';
  }

  /// Parse user input to double (handles comma and dot)
  static double? parseAmount(String input) {
    if (input.trim().isEmpty) return null;

    final normalized = input.trim().replaceAll(',', '.');

    return double.tryParse(normalized);
  }
}
