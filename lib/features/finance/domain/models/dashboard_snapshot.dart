import '../values/money.dart';
import 'category_spending.dart';

/// Totales de solo lectura para el inicio (S6).
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.balance,
    required this.monthIncome,
    required this.monthExpense,
    required this.categorySpending,
    required this.topCategories,
    required this.donutSlices,
    this.previousMonthExpense,
  });

  /// Ingresos menos gastos acumulados de todos los tiempos.
  final Money balance;

  /// Ingresos del mes seleccionado.
  final Money monthIncome;

  /// Gastos del mes seleccionado.
  final Money monthExpense;

  /// Gasto por categoría del mes, de mayor a menor.
  final List<CategorySpending> categorySpending;

  /// Las primeras cuatro categorías con su porcentaje redondeado.
  final List<CategoryShare> topCategories;

  /// Todos los segmentos del donut, en el mismo orden que [categorySpending].
  final List<DonutSlice> donutSlices;

  /// Gastos del mes calendario anterior, o nulo si fueron cero.
  final Money? previousMonthExpense;
}
