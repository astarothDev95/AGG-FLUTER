/// Fecha de calendario de un movimiento (año, mes y día), no un instante.
///
/// El esquema remoto guarda `occurred_at` como `timestamptz`; este es el único
/// lugar documentado que traduce entre ese instante y el día calendario local del
/// usuario, para que la fecha no se desplace de día por la zona horaria.
abstract final class CalendarDate {
  /// Normaliza [value] a la fecha local de año, mes y día (medianoche local).
  static DateTime fromDateTime(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  /// Texto `yyyy-MM-dd` del día calendario de [date].
  static String format(DateTime date) {
    final normalized = fromDateTime(date);
    final month = normalized.month.toString().padLeft(2, '0');
    final day = normalized.day.toString().padLeft(2, '0');
    return '${normalized.year}-$month-$day';
  }

  /// Instante que se envía en `occurred_at`: la medianoche local del día
  /// calendario [date] expresada en UTC.
  static String toWireInstant(DateTime date) =>
      fromDateTime(date).toUtc().toIso8601String();

  /// Convierte un `occurred_at` del servicio al día calendario local.
  ///
  /// [utcOffset] existe solo para poder probar zonas horarias distintas de la del
  /// proceso; en producción se usa la zona local del dispositivo.
  static DateTime fromWireInstant(Object? value, {Duration? utcOffset}) {
    if (value is! String) {
      throw FormatException('Fecha ilegible en la fila del movimiento.', value);
    }
    final instant = DateTime.parse(value);
    final local = utcOffset == null
        ? instant.toLocal()
        : instant.toUtc().add(utcOffset);
    return DateTime(local.year, local.month, local.day);
  }
}
