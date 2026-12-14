import '../values/money.dart';

/// Total gastado en una categoría durante un período.
class CategorySpending {
  const CategorySpending({required this.categoryId, required this.total});

  final String categoryId;
  final Money total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategorySpending &&
          other.categoryId == categoryId &&
          other.total == total;

  @override
  int get hashCode => Object.hash(categoryId, total);

  @override
  String toString() =>
      'CategorySpending(categoryId: $categoryId, total: ${total.format()})';
}

/// Fila de la leyenda del top 4: gasto y porcentaje redondeado del total del mes.
class CategoryShare {
  const CategoryShare({
    required this.categoryId,
    required this.total,
    required this.percent,
  });

  final String categoryId;
  final Money total;
  final int percent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryShare &&
          other.categoryId == categoryId &&
          other.total == total &&
          other.percent == percent;

  @override
  int get hashCode => Object.hash(categoryId, total, percent);

  @override
  String toString() =>
      'CategoryShare(categoryId: $categoryId, total: ${total.format()}, '
      'percent: $percent)';
}

/// Segmento del donut de gastos del mes.
class DonutSlice {
  const DonutSlice({
    required this.categoryId,
    required this.total,
    required this.fraction,
    required this.startDegrees,
    required this.sweepDegrees,
  });

  final String categoryId;
  final Money total;

  /// Proporción del gasto total del mes entre 0 y 1.
  final double fraction;

  /// Ángulo inicial en grados; el primer segmento empieza en -90.
  final double startDegrees;

  /// Ángulo barrido en grados.
  final double sweepDegrees;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DonutSlice &&
          other.categoryId == categoryId &&
          other.total == total &&
          other.fraction == fraction &&
          other.startDegrees == startDegrees &&
          other.sweepDegrees == sweepDegrees;

  @override
  int get hashCode =>
      Object.hash(categoryId, total, fraction, startDegrees, sweepDegrees);

  @override
  String toString() =>
      'DonutSlice(categoryId: $categoryId, total: ${total.format()}, '
      'fraction: $fraction, startDegrees: $startDegrees, '
      'sweepDegrees: $sweepDegrees)';
}
