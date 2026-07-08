import 'package:intl/intl.dart';

/// Utilidad para formatear fechas en la aplicación.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _shortFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _longFormat = DateFormat('dd \'de\' MMMM \'de\' yyyy', 'es');
  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');

  /// Formatea una fecha en formato corto: 08/07/2026
  static String short(DateTime date) => _shortFormat.format(date);

  /// Formatea una fecha en formato largo: 8 de julio de 2026
  static String long(DateTime date) {
    try {
      return _longFormat.format(date);
    } catch (_) {
      return _shortFormat.format(date);
    }
  }

  /// Formatea fecha y hora: 08/07/2026 14:30
  static String dateTime(DateTime date) => _dateTimeFormat.format(date);

  /// Convierte una fecha a formato ISO para almacenamiento en SQLite.
  static String toIso(DateTime date) => date.toIso8601String();

  /// Convierte un string ISO a DateTime, con valor por defecto si es inválido.
  static DateTime fromIso(String? value) {
    if (value == null || value.isEmpty) return DateTime.now();
    return DateTime.tryParse(value) ?? DateTime.now();
  }
}
