import '../values/money.dart';
import '../values/percent_math.dart';
import 'category_spending.dart';

/// Cierre mensual comparado con el mes calendario anterior (S11).
class MonthlySummary {
  const MonthlySummary({
    required this.month,
    required this.income,
    required this.expense,
    required this.previousIncome,
    required this.previousExpense,
    required this.expensesByCategory,
  });

  /// Primer día del mes resumido.
  final DateTime month;
  final Money income;
  final Money expense;
  final Money previousIncome;
  final Money previousExpense;

  /// Gastos del mes agrupados por categoría, de mayor a menor.
  final List<CategorySpending> expensesByCategory;

  Money get balance => income - expense;

  Money get previousBalance => previousIncome - previousExpense;

  int? get incomeChangePercent => percentChange(previousIncome, income);

  int? get expenseChangePercent => percentChange(previousExpense, expense);

  bool get hasPreviousData =>
      previousIncome.isPositive || previousExpense.isPositive;
}

/// Variación porcentual redondeada entre dos importes; nula si previo es cero.
int? percentChange(Money previous, Money current) {
  if (previous.cents == 0) {
    return null;
  }
  return roundedDivision((current.cents - previous.cents) * 100, previous.cents);
}
