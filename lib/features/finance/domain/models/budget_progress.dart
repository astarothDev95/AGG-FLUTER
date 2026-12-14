import '../values/money.dart';

/// Límite mensual configurado (S9).
class BudgetLimit {
  const BudgetLimit({required this.id, required this.limit, this.categoryId});

  final String id;

  /// Categoría limitada; nulo para el presupuesto general.
  final String? categoryId;

  final Money limit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetLimit &&
          other.id == id &&
          other.categoryId == categoryId &&
          other.limit == limit;

  @override
  int get hashCode => Object.hash(id, categoryId, limit);

  @override
  String toString() =>
      'BudgetLimit(id: $id, categoryId: $categoryId, '
      'limit: ${limit.format()})';
}

/// Avance de un límite mensual frente al gasto del mes.
class BudgetProgress {
  const BudgetProgress({
    required this.spent,
    required this.available,
    required this.ratio,
    required this.percent,
  });

  final Money spent;

  /// `max(limite - gastado, 0)`.
  final Money available;

  /// Proporción visual limitada al rango 0..1.
  final double ratio;

  /// Porcentaje truncado; puede superar 100 si se gastó de más.
  final int percent;
}

/// Cruce de un umbral de presupuesto preparado tras guardar un gasto (S10).
class BudgetAlert {
  const BudgetAlert({
    required this.budgetId,
    required this.month,
    required this.thresholdPercent,
  });

  final String budgetId;

  /// Primer día del mes calendario del gasto.
  final DateTime month;

  final int thresholdPercent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetAlert &&
          other.budgetId == budgetId &&
          other.month == month &&
          other.thresholdPercent == thresholdPercent;

  @override
  int get hashCode => Object.hash(budgetId, month, thresholdPercent);

  @override
  String toString() =>
      'BudgetAlert(budgetId: $budgetId, month: $month, '
      'thresholdPercent: $thresholdPercent)';
}
