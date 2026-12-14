import '../entities/finance_transaction.dart';
import '../models/budget_progress.dart';
import '../values/month_period.dart';

/// Evalúa cruces de 80% y 100% al guardar o editar un gasto (S10).
///
/// `transactions` es el historial persistido antes del guardado (incluye a
/// `previous` cuando es una edición); `previous` es el movimiento original que
/// se reemplaza, si existe. El resultado trae como máximo una alerta por
/// presupuesto: el umbral más alto recién cruzado.
class EvaluateBudgetAlertsUseCase {
  List<BudgetAlert> call({
    required FinanceTransaction input,
    required Iterable<FinanceTransaction> transactions,
    required Iterable<BudgetLimit> budgets,
    FinanceTransaction? previous,
  }) {
    if (input.type != FinanceTransactionType.expense) {
      return const <BudgetAlert>[];
    }
    final inputMonth = firstDayOfMonth(input.date);
    final entries = transactions
        .where(
          (transaction) =>
              transaction.type == FinanceTransactionType.expense &&
              isSameMonth(transaction.date, inputMonth),
        )
        .toList(growable: false);

    final alerts = <BudgetAlert>[];
    for (final budget in budgets) {
      if (budget.limit.cents <= 0) {
        continue;
      }
      final limitCents = BigInt.from(budget.limit.cents);
      var before = BigInt.zero;
      for (final entry in entries) {
        if (budget.categoryId == null ||
            entry.categoryId == budget.categoryId) {
          before += BigInt.from(entry.amount.cents);
        }
      }

      final previousTransaction = previous;
      final previousApplies = previousTransaction != null &&
          previousTransaction.type == FinanceTransactionType.expense &&
          isSameMonth(previousTransaction.date, inputMonth) &&
          (budget.categoryId == null ||
              previousTransaction.categoryId == budget.categoryId);
      final appliesToInput =
          budget.categoryId == null || budget.categoryId == input.categoryId;

      var projected = before;
      if (previousApplies) {
        projected -= BigInt.from(previousTransaction.amount.cents);
      }
      if (appliesToInput) {
        projected += BigInt.from(input.amount.cents);
      }

      int? highest;
      for (final threshold in const <int>[80, 100]) {
        final limitAtThreshold = limitCents * BigInt.from(threshold);
        final reached = projected * BigInt.from(100) >= limitAtThreshold;
        final alreadyReached = before * BigInt.from(100) >= limitAtThreshold;
        if (reached && !alreadyReached) {
          if (highest == null || threshold > highest) {
            highest = threshold;
          }
        }
      }
      if (highest != null) {
        alerts.add(
          BudgetAlert(
            budgetId: budget.id,
            month: inputMonth,
            thresholdPercent: highest,
          ),
        );
      }
    }
    return List<BudgetAlert>.unmodifiable(alerts);
  }
}
