import '../models/budget_progress.dart';
import '../values/money.dart';

/// Calcula gastado, disponible, ratio y porcentaje de un límite (S9).
class CalculateBudgetProgressUseCase {
  BudgetProgress call({
    required Money limit,
    required Money spent,
  }) {
    final limitCents = limit.cents;
    if (limitCents <= 0) {
      return BudgetProgress(
        spent: spent,
        available: const Money.fromCents(0),
        ratio: 0.0,
        percent: 0,
      );
    }
    final remaining = limitCents - spent.cents;
    final rawRatio = spent.cents / limitCents;
    return BudgetProgress(
      spent: spent,
      available: Money.fromCents(remaining > 0 ? remaining : 0),
      ratio: rawRatio.clamp(0.0, 1.0).toDouble(),
      percent: (spent.cents * 100) ~/ limitCents,
    );
  }
}
