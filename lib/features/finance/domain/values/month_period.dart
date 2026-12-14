import '../entities/finance_transaction.dart';
import '../models/category_spending.dart';
import 'money.dart';

/// `true` si [date] cae en el mismo año y mes calendario que [month].
bool isSameMonth(DateTime date, DateTime month) =>
    date.year == month.year && date.month == month.month;

/// Primer día del mes de [date], usado como clave estable de mes.
DateTime firstDayOfMonth(DateTime date) => DateTime(date.year, date.month, 1);

/// Primer día del mes calendario anterior a [date].
DateTime previousMonthOf(DateTime date) =>
    DateTime(date.year, date.month - 1, 1);

/// Total gastado por categoría en [month], ordenado de mayor a menor.
///
/// Los empates conservan el orden de primera aparición en [transactions].
List<CategorySpending> expensesByCategoryForMonth(
  Iterable<FinanceTransaction> transactions,
  DateTime month,
) {
  final totals = <String, int>{};
  final order = <String, int>{};
  for (final transaction in transactions) {
    if (transaction.type != FinanceTransactionType.expense ||
        !isSameMonth(transaction.date, month)) {
      continue;
    }
    final cents = transaction.amount.cents;
    order.putIfAbsent(transaction.categoryId, () => order.length);
    totals.update(
      transaction.categoryId,
      (total) => total + cents,
      ifAbsent: () => cents,
    );
  }
  final entries = totals.entries.toList()
    ..sort((a, b) {
      final byTotal = b.value.compareTo(a.value);
      if (byTotal != 0) {
        return byTotal;
      }
      return (order[a.key] ?? 0).compareTo(order[b.key] ?? 0);
    });
  return List<CategorySpending>.unmodifiable(
    entries.map(
      (entry) => CategorySpending(
        categoryId: entry.key,
        total: Money.fromCents(entry.value),
      ),
    ),
  );
}
