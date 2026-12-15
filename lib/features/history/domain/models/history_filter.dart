import 'package:agg/features/categories/domain/entities/category.dart';

/// Filtros del historial (S8). Un campo nulo significa «sin filtro».
class HistoryFilter {
  const HistoryFilter({
    this.type,
    this.categoryId,
    this.from,
    this.to,
  });

  final CategoryType? type;
  final String? categoryId;
  final DateTime? from;
  final DateTime? to;

  /// `true` cuando ningún filtro se aparta del valor por defecto.
  bool get isDefault =>
      type == null && categoryId == null && from == null && to == null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HistoryFilter &&
          other.type == type &&
          other.categoryId == categoryId &&
          other.from == from &&
          other.to == to;

  @override
  int get hashCode => Object.hash(type, categoryId, from, to);
}
