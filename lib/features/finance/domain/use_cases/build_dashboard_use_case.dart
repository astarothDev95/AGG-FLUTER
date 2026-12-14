import '../entities/finance_transaction.dart';
import '../models/category_spending.dart';
import '../models/dashboard_snapshot.dart';
import '../values/money.dart';
import '../values/month_period.dart';
import '../values/percent_math.dart';

/// Construye los totales del inicio para un mes calendario (S6).
class BuildDashboardUseCase {
  DashboardSnapshot call(
    Iterable<FinanceTransaction> transactions, {
    required DateTime month,
  }) {
    final all = transactions.toList(growable: false);
    final selectedMonth = firstDayOfMonth(month);
    final previousMonth = previousMonthOf(selectedMonth);

    var allIncome = 0;
    var allExpense = 0;
    var monthIncome = 0;
    var monthExpense = 0;
    var previousExpense = 0;

    for (final transaction in all) {
      final cents = transaction.amount.cents;
      if (transaction.type == FinanceTransactionType.income) {
        allIncome += cents;
      } else {
        allExpense += cents;
      }
      if (isSameMonth(transaction.date, selectedMonth)) {
        if (transaction.type == FinanceTransactionType.income) {
          monthIncome += cents;
        } else {
          monthExpense += cents;
        }
      } else if (transaction.type == FinanceTransactionType.expense &&
          isSameMonth(transaction.date, previousMonth)) {
        previousExpense += cents;
      }
    }

    final spending = expensesByCategoryForMonth(all, selectedMonth);
    final topCategories = List<CategoryShare>.unmodifiable(
      spending.take(4).map(
            (item) => CategoryShare(
              categoryId: item.categoryId,
              total: item.total,
              percent: roundedSharePercent(
                item.total.cents,
                monthExpense,
              ),
            ),
          ),
    );

    final slices = <DonutSlice>[];
    if (monthExpense > 0) {
      var cumulativeCents = 0;
      for (final item in spending) {
        final fraction = item.total.cents / monthExpense;
        slices.add(
          DonutSlice(
            categoryId: item.categoryId,
            total: item.total,
            fraction: fraction,
            startDegrees: -90.0 + (cumulativeCents / monthExpense) * 360.0,
            sweepDegrees: fraction * 360.0,
          ),
        );
        cumulativeCents += item.total.cents;
      }
    }

    return DashboardSnapshot(
      balance: Money.fromCents(allIncome - allExpense),
      monthIncome: Money.fromCents(monthIncome),
      monthExpense: Money.fromCents(monthExpense),
      categorySpending: spending,
      topCategories: topCategories,
      donutSlices: List<DonutSlice>.unmodifiable(slices),
      previousMonthExpense:
          previousExpense == 0 ? null : Money.fromCents(previousExpense),
    );
  }
}
