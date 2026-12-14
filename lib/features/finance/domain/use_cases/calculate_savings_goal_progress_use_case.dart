import '../entities/finance_transaction.dart';
import '../models/savings_goal_progress.dart';
import '../values/money.dart';

/// Calcula el avance de la meta de ahorro con totales de todos los tiempos (S9).
class CalculateSavingsGoalProgressUseCase {
  SavingsGoalProgress call({
    required Iterable<FinanceTransaction> transactions,
    required Money target,
  }) {
    var income = 0;
    var expense = 0;
    for (final transaction in transactions) {
      if (transaction.type == FinanceTransactionType.income) {
        income += transaction.amount.cents;
      } else {
        expense += transaction.amount.cents;
      }
    }
    final net = income - expense;
    final saved = Money.fromCents(net < 0 ? 0 : net);
    final targetCents = target.cents;
    if (targetCents <= 0) {
      return SavingsGoalProgress(
        saved: saved,
        target: target,
        ratio: 0.0,
        percent: 0,
        isComplete: false,
      );
    }
    final rawRatio = saved.cents / targetCents;
    final rawPercent = (saved.cents * 100) ~/ targetCents;
    return SavingsGoalProgress(
      saved: saved,
      target: target,
      ratio: rawRatio.clamp(0.0, 1.0).toDouble(),
      percent: rawPercent > 100 ? 100 : rawPercent,
      isComplete: saved.cents >= targetCents,
    );
  }
}
