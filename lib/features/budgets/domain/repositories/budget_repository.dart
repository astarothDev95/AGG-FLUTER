import 'package:agg/features/finance/domain/values/money.dart';

import '../entities/budget.dart';

/// Consulta y configuración de los límites mensuales del usuario (S9).
abstract interface class BudgetRepository {
  /// Devuelve los límites configurados: el general y los de cada categoría.
  Future<List<Budget>> getAll();

  /// Guarda el límite del presupuesto general ([categoryId] nulo) o de una
  /// categoría de egreso; actualiza la fila existente de esa misma clave y solo
  /// inserta cuando no existe, sin crear duplicados.
  Future<Budget> upsert({String? categoryId, required Money limit});
}
