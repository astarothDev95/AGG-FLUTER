import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/use_cases/build_dashboard_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/compare_month_expenses_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/home/domain/use_cases/load_home_dashboard_use_case.dart';
import 'package:agg/features/home/presentation/view_models/home_view_model.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';

import 'home_doubles.dart';

/// Categoría de prueba con color e ícono deterministas.
Category homeCategory({
  required String id,
  required String name,
  CategoryType type = CategoryType.expense,
  CategoryIcon iconKey = CategoryIcon.food,
  int colour = 0xFFF5A623,
}) =>
    Category(
      id: id,
      name: name,
      type: type,
      iconKey: iconKey,
      colour: colour,
      isDefault: true,
    );

/// Movimiento de prueba para los dobles remotos.
RegisteredMovement homeMovement({
  required String id,
  required CategoryType type,
  required int cents,
  required String categoryId,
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

/// Arma un [HomeViewModel] sobre los dobles escritos a mano, sin red.
HomeViewModel buildHomeViewModel({
  required FakeRemoteMovementRepository movements,
  required FakeCategoryRepository categories,
  DateTime? now,
}) =>
    HomeViewModel(
      LoadHomeDashboardUseCase(
        movements: movements,
        categories: categories,
        buildDashboard: BuildDashboardUseCase(),
        compareMonthExpenses: CompareMonthExpensesUseCase(),
      ),
      now: () => now ?? DateTime(2026, 5, 20),
    );
