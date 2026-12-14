import '../values/money.dart';

/// Avance de la meta de ahorro (S9).
class SavingsGoalProgress {
  const SavingsGoalProgress({
    required this.saved,
    required this.target,
    required this.ratio,
    required this.percent,
    required this.isComplete,
  });

  /// Ahorro neto de todos los tiempos pisado en cero, sin recortar al objetivo.
  final Money saved;

  final Money target;

  /// Proporción visual limitada al rango 0..1.
  final double ratio;

  /// Porcentaje truncado y limitado a 100.
  final int percent;

  /// `true` cuando [saved] alcanza o supera [target].
  final bool isComplete;
}
