const List<String> _monthAbbreviations = <String>[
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

/// Fecha calendario visible del formulario, sin hora ni zona horaria (S7).
String formatSpanishDate(DateTime date) =>
    '${date.day} ${_monthAbbreviations[date.month - 1]} ${date.year}';
