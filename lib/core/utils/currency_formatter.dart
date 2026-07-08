import 'package:intl/intl.dart';

/// Utilidad para formatear valores monetarios en la aplicación.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  /// Formatea un valor numérico como moneda, por ejemplo: $ 12.000
  static String format(num value) {
    return _formatter.format(value);
  }

  /// Formatea un valor numérico como moneda sin el símbolo.
  static String formatPlain(num value) {
    return NumberFormat('#,##0', 'es_CO').format(value);
  }

  /// Convierte un texto ingresado por el usuario a un valor numérico.
  static double parse(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9.,-]'), '').replaceAll(',', '');
    return double.tryParse(cleaned) ?? 0;
  }
}
