import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat tryFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);
  static final DateFormat dayMonth = DateFormat('d MMM', 'tr_TR');
  static final DateFormat fullDate = DateFormat('d MMMM y', 'tr_TR');
  static final DateFormat monthYear = DateFormat('MMMM y', 'tr_TR');

  static String money(num value) => tryFormat.format(value);

  static String monthKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$y-$m';
  }
}
