const List<String> spanishMonthNames = <String>[
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

const List<String> spanishMonthAbbreviations = <String>[
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

/// Encabezado de mes del historial: «diciembre 2026» (S8).
String formatSpanishMonthYear(DateTime date) =>
    '${spanishMonthNames[date.month - 1]} ${date.year}';

/// Fecha corta del chip de rango: «d/M» (S8).
String formatShortDayMonth(DateTime date) => '${date.day}/${date.month}';

/// Fecha de fila «d MMM» y «Hoy, d MMM» para el día calendario actual (S8).
String formatHistoryDate(DateTime date, {DateTime? today}) {
  final day = '${date.day} ${spanishMonthAbbreviations[date.month - 1]}';
  final now = today ?? DateTime.now();
  final isToday =
      date.year == now.year && date.month == now.month && date.day == now.day;
  return isToday ? 'Hoy, $day' : day;
}
