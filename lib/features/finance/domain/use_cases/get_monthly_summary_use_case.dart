import '../entities/finance_transaction.dart';
import '../models/monthly_summary.dart';
import '../values/money.dart';
import '../values/month_period.dart';

/// Construye el resumen mensual comparado con el mes anterior (S11).
class GetMonthlySummaryUseCase {
  MonthlySummary call(
    Iterable<FinanceTransaction> transactions, {
    required DateTime month,
  }) {
    final all = transactions.toList(growable: false);
    final selectedMonth = firstDayOfMonth(month);
    final previousMonth = previousMonthOf(selectedMonth);

    var income = 0;
    var expense = 0;
    var previousIncome = 0;
    var previousExpense = 0;

    for (final transaction in all) {
      final cents = transaction.amount.cents;
      final isIncome = transaction.type == FinanceTransactionType.income;
      if (isSameMonth(transaction.date, selectedMonth)) {
        if (isIncome) {
          income += cents;
        } else {
          expense += cents;
        }
      } else if (isSameMonth(transaction.date, previousMonth)) {
        if (isIncome) {
          previousIncome += cents;
        } else {
          previousExpense += cents;
        }
      }
    }

    return MonthlySummary(
      month: selectedMonth,
      income: Money.fromCents(income),
      expense: Money.fromCents(expense),
      previousIncome: Money.fromCents(previousIncome),
      previousExpense: Money.fromCents(previousExpense),
      expensesByCategory: expensesByCategoryForMonth(all, selectedMonth),
    );
  }
}
