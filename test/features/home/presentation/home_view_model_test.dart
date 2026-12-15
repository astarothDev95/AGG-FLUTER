import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/use_cases/build_dashboard_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/compare_month_expenses_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/home/domain/use_cases/load_home_dashboard_use_case.dart';
import 'package:agg/features/home/presentation/view_models/home_view_model.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/home_doubles.dart';

const Category _food = Category(
  id: 'food',
  name: 'Comida',
  type: CategoryType.expense,
  iconKey: CategoryIcon.food,
  colour: 0xFFF5A623,
  isDefault: true,
);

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
  LoadHomeDashboardUseCase useCase(
    FakeRemoteMovementRepository movements,
    FakeCategoryRepository categories,
  ) =>
      LoadHomeDashboardUseCase(
        movements: movements,
        categories: categories,
        buildDashboard: BuildDashboardUseCase(),
        compareMonthExpenses: CompareMonthExpensesUseCase(),
      );

  test('expone carga y luego datos; el alternador de importes vive acá',
      () async {
    final gate = Completer<void>();
    final movements = FakeRemoteMovementRepository()
      ..gate = gate
      ..movements.add(
        _movement(
          id: 'm1',
          type: CategoryType.income,
          cents: 100000,
          categoryId: 'salary',
          date: DateTime(2026, 5, 2),
        ),
      );
    final categories = FakeCategoryRepository()..categories.add(_food);
    final viewModel = HomeViewModel(
      useCase(movements, categories),
      now: () => DateTime(2026, 5, 20),
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.status, HomeStatus.loading);
    expect(viewModel.isLoading, isTrue);

    final pending = viewModel.load();
    expect(viewModel.status, HomeStatus.loading);
    expect(viewModel.isLoading, isTrue);

    gate.complete();
    await pending;

    expect(viewModel.status, HomeStatus.data);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.dashboard!.snapshot.monthIncome.cents, 100000);
    expect(viewModel.amountsVisible, isTrue);

    viewModel.toggleAmountsVisibility();
    expect(viewModel.amountsVisible, isFalse);
    viewModel.toggleAmountsVisibility();
    expect(viewModel.amountsVisible, isTrue);
  });

  test('sin movimientos queda en estado vacío con ceros reales', () async {
    final viewModel = HomeViewModel(
      useCase(FakeRemoteMovementRepository(), FakeCategoryRepository()),
      now: () => DateTime(2026, 5, 20),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HomeStatus.empty);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.dashboard!.snapshot.balance.cents, 0);
    expect(viewModel.dashboard!.snapshot.categorySpending, isEmpty);
    expect(
      viewModel.dashboard!.comparison.message,
      'Sin gastos del mes anterior para comparar.',
    );
  });

  test('falla de red muestra mensaje y el reintento vuelve a datos', () async {
    final movements = FakeRemoteMovementRepository()
      ..getAllResponses.addAll(<Object>[
        const RemoteFailure(RemoteFailure.unreachableMessage),
        <RegisteredMovement>[
          _movement(
            id: 'm1',
            type: CategoryType.expense,
            cents: 1500,
            categoryId: 'food',
            date: DateTime(2026, 5, 2),
          ),
        ],
      ]);
    final categories = FakeCategoryRepository()..categories.add(_food);
    final viewModel = HomeViewModel(
      useCase(movements, categories),
      now: () => DateTime(2026, 5, 20),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HomeStatus.error);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, RemoteFailure.unreachableMessage);
    expect(viewModel.dashboard, isNull);

    await viewModel.load();

    expect(viewModel.status, HomeStatus.data);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.dashboard!.snapshot.monthExpense.cents, 1500);
    expect(movements.getAllCalls, 2);
  });
}
