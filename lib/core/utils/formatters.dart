import 'package:intl/intl.dart';

class AppFormatters {
  static final NumberFormat _numFormat = NumberFormat('#,##0.##');

  static String number(double value) => _numFormat.format(value);

  static String compact(double value) {
    final abs = value.abs();
    if (abs >= 1e9) return '${(value / 1e9).toStringAsFixed(1)}B';
    if (abs >= 1e6) return '${(value / 1e6).toStringAsFixed(1)}M';
    if (abs >= 1e3) return '${(value / 1e3).toStringAsFixed(1)}K';
    return _numFormat.format(value);
  }

  static String currency(double value, {String symbol = ''}) {
    final formatted = _numFormat.format(value);
    if (symbol.trim().isEmpty) return formatted;
    return '$formatted $symbol';
  }

  static String dateOnly(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('yyyy/MM/dd').format(dt);
  }

  static String dateTime(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('yyyy/MM/dd  HH:mm').format(dt);
  }
}
