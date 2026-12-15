import 'package:agg/features/finance/domain/values/money.dart';

/// Límite mensual configurado por el usuario (S9).
///
/// [categoryId] es `null` para el presupuesto general y el identificador de una
/// categoría de egreso para un límite por categoría.
class Budget {
  const Budget({
    required this.id,
    this.categoryId,
    required this.limit,
  });

  /// Identificador que asigna el servicio remoto.
  final String id;

  /// Categoría limitada; `null` para el presupuesto general.
  final String? categoryId;

  /// Importe máximo mensual, exacto en [Money].
  final Money limit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Budget &&
          other.id == id &&
          other.categoryId == categoryId &&
          other.limit == limit;

  @override
  int get hashCode => Object.hash(id, categoryId, limit);

  @override
  String toString() =>
      'Budget(id: $id, categoryId: $categoryId, limit: ${limit.format()})';
}
