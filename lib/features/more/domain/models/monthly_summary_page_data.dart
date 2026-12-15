import '../../../categories/domain/entities/category.dart';
import '../../../finance/domain/models/month_expense_comparison.dart';
import '../../../finance/domain/models/monthly_summary.dart';

/// Datos del resumen mensual calculados por el dominio sobre filas remotas
/// (S11, S13, S16).
class MonthlySummaryPageData {
  const MonthlySummaryPageData({
    required this.summary,
    required this.comparison,
    required this.categories,
  });

  final MonthlySummary summary;
  final MonthExpenseComparison comparison;

  /// Categorías del usuario indexadas por identificador, para nombre, ícono y
  /// color de la lista de gastos por categoría.
  final Map<String, Category> categories;

  /// `true` cuando el mes seleccionado no tiene ningún movimiento.
  bool get isEmptyMonth => summary.income.isZero && summary.expense.isZero;
}
