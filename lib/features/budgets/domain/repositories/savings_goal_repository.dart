import 'package:agg/features/finance/domain/values/money.dart';

import '../entities/savings_goal.dart';

/// Consulta y configuración de la meta de ahorro del usuario (S9).
abstract interface class SavingsGoalRepository {
  /// Devuelve la meta creada más recientemente, o `null` si no hay ninguna.
  Future<SavingsGoal?> getLatest();

  /// Guarda la meta: actualiza la fila más reciente si existe y solo inserta
  /// cuando todavía no hay ninguna (la base no impone una única por usuario).
  Future<SavingsGoal> upsert({required String name, required Money target});
}
