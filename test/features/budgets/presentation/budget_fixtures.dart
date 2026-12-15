import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';

/// Categoría tipada de prueba para el presupuesto (S9, S17).
Category budgetCategory({
  required String id,
  required String name,
  CategoryType type = CategoryType.expense,
  CategoryIcon iconKey = CategoryIcon.food,
  int colour = 0xFFF5A623,
  bool isDefault = true,
}) =>
    Category(
      id: id,
      name: name,
      type: type,
      iconKey: iconKey,
      colour: colour,
      isDefault: isDefault,
    );

/// Límite mensual de prueba, general cuando [categoryId] es nulo (S9).
Budget budget({
  required String id,
  String? categoryId,
  required int cents,
}) =>
    Budget(
      id: id,
      categoryId: categoryId,
      limit: Money.fromCents(cents),
    );

/// Movimiento remoto de prueba para el presupuesto (S9).
RegisteredMovement budgetMovement({
  required String id,
  required String categoryId,
  required CategoryType type,
  required int cents,
  required DateTime date,
}) =>
    RegisteredMovement(
      id: id,
      accountId: 'a1',
      categoryId: categoryId,
      type: type,
      amount: Money.fromCents(cents),
      date: date,
    );
