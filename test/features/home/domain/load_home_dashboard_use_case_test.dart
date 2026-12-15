import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/use_cases/build_dashboard_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/compare_month_expenses_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/home/domain/use_cases/load_home_dashboard_use_case.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/home_doubles.dart';

RegisteredMovement _movement({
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

void main() {
  const food = Category(
    id: 'food',
    name: 'Comida',
    type: CategoryType.expense,
    iconKey: CategoryIcon.food,
    colour: 0xFFF5A623,
    isDefault: true,
  );
  const salary = Category(
    id: 'salary',
    name: 'Sueldo',
    type: CategoryType.income,
    iconKey: CategoryIcon.salary,
    colour: 0xFF1E8E4E,
    isDefault: true,
  );

  LoadHomeDashboardUseCase buildUseCase(
    FakeRemoteMovementRepository movements,
    FakeCategoryRepository categories,
  ) =>
      LoadHomeDashboardUseCase(
        movements: movements,
        categories: categories,
        buildDashboard: BuildDashboardUseCase(),
        compareMonthExpenses: CompareMonthExpensesUseCase(),
      );

  test('alimenta el tablero con los movimientos y categorías remotos', () async {
    final movements = FakeRemoteMovementRepository()
      ..movements.addAll(<RegisteredMovement>[
        _movement(
          id: 'm1',
          type: CategoryType.income,
          cents: 100000,
          categoryId: 'salary',
          date: DateTime(2026, 5, 2),
        ),
        _movement(
          id: 'm2',
          type: CategoryType.expense,
          cents: 15000,
          categoryId: 'food',
          date: DateTime(2026, 5, 10),
        ),
        _movement(
          id: 'm3',
          type: CategoryType.expense,
          cents: 20000,
          categoryId: 'food',
          date: DateTime(2026, 4, 10),
        ),
        _movement(
          id: 'm4',
          type: CategoryType.income,
          cents: 5000,
          categoryId: 'salary',
          date: DateTime(2026, 4, 1),
        ),
      ]);
    final categories = FakeCategoryRepository()
      ..categories.addAll(<Category>[food, salary]);

    final dashboard = await buildUseCase(movements, categories)(
      month: DateTime(2026, 5, 20),
    );

    expect(movements.getAllCalls, 1);
    expect(categories.getAllCalls, 1);
    expect(dashboard.transactionCount, 4);
    expect(dashboard.hasMovements, isTrue);
    expect(dashboard.snapshot.balance.cents, 70000);
    expect(dashboard.snapshot.monthIncome.cents, 100000);
    expect(dashboard.snapshot.monthExpense.cents, 15000);
    expect(dashboard.snapshot.previousMonthExpense?.cents, 20000);
    expect(dashboard.snapshot.topCategories, hasLength(1));
    expect(dashboard.snapshot.topCategories.single.categoryId, 'food');
    expect(dashboard.snapshot.topCategories.single.percent, 100);
    expect(dashboard.snapshot.topCategories.single.total.cents, 15000);
    expect(
      dashboard.comparison.message,
      'Has gastado 25% menos que el mes anterior.',
    );
    expect(dashboard.categories.keys, containsAll(<String>['food', 'salary']));
    expect(dashboard.categories['food'], food);
  });

  test('sin movimientos devuelve ceros y la comparación sin referencia', () async {
    final dashboard = await buildUseCase(
      FakeRemoteMovementRepository(),
      FakeCategoryRepository()..categories.addAll(<Category>[food, salary]),
    )(month: DateTime(2026, 5, 20));

    expect(dashboard.transactionCount, 0);
    expect(dashboard.hasMovements, isFalse);
    expect(dashboard.snapshot.balance.cents, 0);
    expect(dashboard.snapshot.monthIncome.cents, 0);
    expect(dashboard.snapshot.monthExpense.cents, 0);
    expect(dashboard.snapshot.categorySpending, isEmpty);
    expect(
      dashboard.comparison.message,
      'Sin gastos del mes anterior para comparar.',
    );
  });

  test('propaga el fallo remoto al ViewModel', () async {
    final movements = FakeRemoteMovementRepository()
      ..getAllResponses.add(const FormatException('caído'));
    final useCase = buildUseCase(movements, FakeCategoryRepository());

    await expectLater(
      () => useCase(month: DateTime(2026, 5, 1)),
      throwsA(isA<FormatException>()),
    );
  });
}
