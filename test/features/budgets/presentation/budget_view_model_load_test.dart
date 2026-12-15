import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/budgets/domain/entities/savings_goal.dart';
import 'package:agg/features/budgets/presentation/view_models/budget_view_model.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter_test/flutter_test.dart';

import 'budgets_doubles.dart';
import 'budget_fixtures.dart';

void main() {
  test('carga y calcula gasto del mes, límites, disponible y porcentajes',
      () async {
    final harness = BudgetHarness();
    final gate = Completer<void>();
    harness.movementRepository.gate = gate;
    harness.categoryRepository.categories.addAll(<Category>[
      budgetCategory(id: 'food', name: 'Comida'),
      budgetCategory(
        id: 'fun',
        name: 'Ocio',
        iconKey: CategoryIcon.entertainment,
      ),
      budgetCategory(
        id: 'salary',
        name: 'Sueldo',
        type: CategoryType.income,
        iconKey: CategoryIcon.salary,
      ),
    ]);
    harness.budgetRepository.budgets.addAll(<Budget>[
      budget(id: 'b-general', cents: 100000),
      budget(id: 'b-food', categoryId: 'food', cents: 30000),
      budget(id: 'b-fun', categoryId: 'fun', cents: 30000),
      budget(id: 'b-income', categoryId: 'salary', cents: 50000),
    ]);
    harness.savingsGoalRepository.latest = SavingsGoal(
      name: 'Viaje',
      target: const Money.fromCents(200000),
      createdAt: DateTime(2026, 1, 1),
    );
    harness.movementRepository.movements.addAll(<RegisteredMovement>[
      budgetMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 10000,
        date: DateTime(2026, 5, 3),
      ),
      budgetMovement(
        id: 'm2',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 500,
        date: DateTime(2026, 5, 9),
      ),
      budgetMovement(
        id: 'm3',
        categoryId: 'fun',
        type: CategoryType.expense,
        cents: 1000,
        date: DateTime(2026, 5, 10),
      ),
      // Mes anterior: no cuenta para los límites mensuales.
      budgetMovement(
        id: 'm4',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 99999,
        date: DateTime(2026, 4, 20),
      ),
      // Ingreso: cuenta para la meta, no para los gastos.
      budgetMovement(
        id: 'm5',
        categoryId: 'salary',
        type: CategoryType.income,
        cents: 150000,
        date: DateTime(2025, 12, 1),
      ),
    ]);

    final viewModel = harness.buildViewModel(now: DateTime(2026, 5, 20));
    addTearDown(viewModel.dispose);

    expect(viewModel.status, BudgetStatus.loading);
    final pending = viewModel.load();
    expect(viewModel.status, BudgetStatus.loading);

    gate.complete();
    await pending;

    expect(viewModel.status, BudgetStatus.data);
    expect(viewModel.errorMessage, isNull);
    final data = viewModel.data!;
    expect(data.generalLimit, const Money.fromCents(100000));
    expect(data.generalProgress.spent, const Money.fromCents(11500));
    expect(data.generalProgress.available, const Money.fromCents(88500));
    expect(data.generalProgress.ratio, closeTo(0.115, 1e-12));
    expect(data.generalProgress.percent, 11);
    expect(data.expenseCategories.map((c) => c.id), <String>['food', 'fun']);
    expect(data.categoryBudgets.map((row) => row.category.id),
        <String>['food', 'fun']);
    final food = data.categoryBudgets.first;
    expect(food.progress.spent, const Money.fromCents(10500));
    expect(food.progress.available, const Money.fromCents(19500));
    expect(food.progress.percent, 35);
    expect(food.progress.ratio, closeTo(0.35, 1e-12));
    expect(data.goalName, 'Viaje');
    expect(data.goalProgress!.saved, const Money.fromCents(150000 - 11500 - 99999));
    expect(data.goalProgress!.ratio, closeTo(38501 / 200000, 1e-12));
    expect(data.goalProgress!.percent, 19);
    expect(data.goalProgress!.isComplete, isFalse);
  });

  test('sin límites ni meta queda en estado vacío con gasto real', () async {
    final harness = BudgetHarness();
    harness.movementRepository.movements.add(
      budgetMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 1500,
        date: DateTime(2026, 5, 2),
      ),
    );
    final viewModel = harness.buildViewModel(now: DateTime(2026, 5, 20));
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, BudgetStatus.empty);
    expect(viewModel.data!.generalLimit, isNull);
    expect(viewModel.data!.generalProgress.spent, const Money.fromCents(1500));
    expect(viewModel.data!.generalProgress.available, const Money.fromCents(0));
    expect(viewModel.data!.generalProgress.ratio, 0.0);
    expect(viewModel.data!.categoryBudgets, isEmpty);
    expect(viewModel.data!.goalProgress, isNull);
  });

  test('falla remota muestra mensaje y el reintento recupera', () async {
    final harness = BudgetHarness();
    harness.budgetRepository.getAllFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    harness.budgetRepository.budgets.add(
      budget(id: 'b-general', cents: 5000),
    );
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, BudgetStatus.error);
    expect(viewModel.errorMessage, RemoteFailure.unreachableMessage);
    expect(viewModel.data, isNull);

    await viewModel.load();

    expect(viewModel.status, BudgetStatus.data);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.data!.generalLimit, const Money.fromCents(5000));
    expect(harness.budgetRepository.getAllCalls, 2);
  });

  test('refresh conserva los datos visibles mientras recarga', () async {
    final harness = BudgetHarness();
    harness.budgetRepository.budgets.add(
      budget(id: 'b-general', cents: 5000),
    );
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.data!.generalLimit, const Money.fromCents(5000));

    harness.budgetRepository.budgets
      ..clear()
      ..add(budget(id: 'b-general', cents: 9000));
    final gate = Completer<void>();
    harness.budgetRepository.getAllGate = gate;
    final refreshing = viewModel.refresh();

    expect(viewModel.status, BudgetStatus.data);
    expect(viewModel.data!.generalLimit, const Money.fromCents(5000));

    gate.complete();
    await refreshing;
    expect(viewModel.status, BudgetStatus.data);
    expect(viewModel.data!.generalLimit, const Money.fromCents(9000));
  });
}
