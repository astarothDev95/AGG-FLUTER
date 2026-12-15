import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/models/dashboard_snapshot.dart';
import 'package:agg/features/finance/domain/models/month_expense_comparison.dart';

/// Datos del inicio ya calculados por el dominio a partir de las filas remotas
/// de movimientos y categorías (S6, S13, S16).
class HomeDashboard {
  const HomeDashboard({
    required this.snapshot,
    required this.comparison,
    required this.categories,
    required this.transactionCount,
  });

  final DashboardSnapshot snapshot;
  final MonthExpenseComparison comparison;

  /// Categorías del usuario indexadas por identificador, para nombre, ícono y
  /// color de la leyenda y del donut.
  final Map<String, Category> categories;

  /// Cantidad de movimientos remotos leídos (no solo los del mes).
  final int transactionCount;

  bool get hasMovements => transactionCount > 0;

  bool get hasMonthExpenses => snapshot.categorySpending.isNotEmpty;
}
