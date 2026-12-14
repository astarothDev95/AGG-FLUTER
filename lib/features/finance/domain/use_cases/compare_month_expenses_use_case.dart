import '../models/month_expense_comparison.dart';
import '../values/money.dart';
import '../values/percent_math.dart';

/// Comparación «Resumen del mes» del inicio (S6).
class CompareMonthExpensesUseCase {
  MonthExpenseComparison call({
    required Money current,
    Money? previous,
  }) {
    if (previous == null || previous.cents == 0) {
      return const MonthExpenseComparison(
        kind: MonthExpenseComparisonKind.noReference,
        message: 'Sin gastos del mes anterior para comparar.',
      );
    }
    final percent = roundedDivision(
      (previous.cents - current.cents) * 100,
      previous.cents,
    );
    if (percent == 0) {
      return const MonthExpenseComparison(
        kind: MonthExpenseComparisonKind.same,
        percent: 0,
        message: 'Has gastado lo mismo que el mes anterior.',
      );
    }
    if (percent > 0) {
      return MonthExpenseComparison(
        kind: MonthExpenseComparisonKind.less,
        percent: percent,
        message: 'Has gastado $percent% menos que el mes anterior.',
      );
    }
    return MonthExpenseComparison(
      kind: MonthExpenseComparisonKind.more,
      percent: percent,
      message:
          'Has gastado ${percent.abs()}% más que el mes anterior.',
    );
  }
}
