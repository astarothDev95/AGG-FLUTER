/// Rama de la comparación «Resumen del mes» (S6).
enum MonthExpenseComparisonKind { noReference, same, less, more }

/// Comparación de gastos del mes actual contra el mes anterior.
class MonthExpenseComparison {
  const MonthExpenseComparison({
    required this.kind,
    required this.message,
    this.percent,
  });

  final MonthExpenseComparisonKind kind;

  /// Porcentaje con signo: positivo si se gastó menos, negativo si se gastó más
  /// y nulo cuando no hay mes anterior con gastos.
  final int? percent;

  /// Texto exacto que muestra la interfaz.
  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthExpenseComparison &&
          other.kind == kind &&
          other.percent == percent &&
          other.message == message;

  @override
  int get hashCode => Object.hash(kind, percent, message);

  @override
  String toString() => 'MonthExpenseComparison(kind: $kind, percent: $percent, '
      'message: $message)';
}
