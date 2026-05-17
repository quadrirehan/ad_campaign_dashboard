import 'package:intl/intl.dart';

class Formatters {
  // Formats to 7,800
  static String formatCurrency(double amount) {
    return NumberFormat('#,##0', 'en_US').format(amount);
  }

  // Formats 250000 to 250K
  static String formatCompact(int number) {
    return NumberFormat.compact(locale: 'en_US').format(number);
  }

  // Formats percentage with 2 decimal places
  static String formatPercentage(double value) {
    return '${value.toStringAsFixed(2)}%';
  }
}
