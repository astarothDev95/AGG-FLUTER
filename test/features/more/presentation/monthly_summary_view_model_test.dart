import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/use_cases/compare_month_expenses_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/get_monthly_summary_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/more/domain/use_cases/load_monthly_summary_use_case.dart';
import 'package:agg/features/more/presentation/view_models/monthly_summary_view_model.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/use_cases/get_remote_movements_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/more_fakes.dart';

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

LoadMonthlySummaryUseCase _useCase(
  FakeMoreMovementRepository movements,
  FakeMoreCategoryRepository categories,
) =>
    LoadMonthlySummaryUseCase(
      movements: GetRemoteMovementsUseCase(movements),
      categories: categories,
      getMonthlySummary: GetMonthlySummaryUseCase(),
      compareMonthExpenses: CompareMonthExpensesUseCase(),
    );

void main() {
  test('carga, navega al mes anterior y vuelve sin pasar del mes actual',
      () async {
    final gate = Completer<void>();
    final movements = FakeMoreMovementRepository()
      ..getAllGate = gate
      ..movements.add(
        _movement(
          id: 'm1',
          type: CategoryType.expense,
          cents: 15000,
          categoryId: 'food',
          date: DateTime(2026, 5, 10),
        ),
      );
    final categories = FakeMoreCategoryRepository()..categories.add(_food);
    final viewModel = MonthlySummaryViewModel(
      loadUseCase: _useCase(movements, categories),
      now: () => DateTime(2026, 5, 20),
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.status, MoreStatus.loading);
    expect(viewModel.month, DateTime(2026, 5, 1));
    expect(viewModel.canGoNext, isFalse);

    final pending = viewModel.load();
    expect(viewModel.status, MoreStatus.loading);
    gate.complete();
    await pending;

    expect(viewModel.status, MoreStatus.data);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.data!.summary.expense, const Money.fromCents(15000));
    expect(viewModel.month, DateTime(2026, 5, 1));
    expect(viewModel.canGoNext, isFalse);

    await viewModel.showPreviousMonth();
    expect(viewModel.month, DateTime(2026, 4, 1));
    expect(viewModel.canGoNext, isTrue);

    await viewModel.showNextMonth();
    expect(viewModel.month, DateTime(2026, 5, 1));
    expect(viewModel.canGoNext, isFalse);

    await viewModel.showNextMonth();
    expect(viewModel.month, DateTime(2026, 5, 1));
  });

  test('sin movimientos del mes queda en estado vacío', () async {
    final viewModel = MonthlySummaryViewModel(
      loadUseCase: _useCase(
        FakeMoreMovementRepository(),
        FakeMoreCategoryRepository()..categories.add(_food),
      ),
      now: () => DateTime(2026, 5, 20),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, MoreStatus.empty);
    expect(viewModel.data!.summary.income.isZero, isTrue);
    expect(viewModel.data!.summary.expense.isZero, isTrue);
  });

  test('fallo remoto muestra su mensaje y el reintento recupera', () async {
    final movements = FakeMoreMovementRepository()
      ..getAllFailures.addAll(<Object>[
        const RemoteFailure(RemoteFailure.unreachableMessage),
      ])
      ..movements.add(
        _movement(
          id: 'm1',
          type: CategoryType.expense,
          cents: 1500,
          categoryId: 'food',
          date: DateTime(2026, 5, 2),
        ),
      );
    final categories = FakeMoreCategoryRepository()..categories.add(_food);
    final viewModel = MonthlySummaryViewModel(
      loadUseCase: _useCase(movements, categories),
      now: () => DateTime(2026, 5, 20),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, MoreStatus.error);
    expect(viewModel.errorMessage, RemoteFailure.unreachableMessage);
    expect(viewModel.data, isNull);

    await viewModel.load();
    expect(viewModel.status, MoreStatus.data);
    expect(viewModel.errorMessage, isNull);
    expect(movements.getAllCalls, 2);
  });

  test('recalcular refrescando no oculta los datos ya cargados', () async {
    final movements = FakeMoreMovementRepository()
      ..movements.add(
        _movement(
          id: 'm1',
          type: CategoryType.expense,
          cents: 1500,
          categoryId: 'food',
          date: DateTime(2026, 5, 2),
        ),
      );
    final viewModel = MonthlySummaryViewModel(
      loadUseCase: _useCase(
        movements,
        FakeMoreCategoryRepository()..categories.add(_food),
      ),
      now: () => DateTime(2026, 5, 20),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, MoreStatus.data);

    movements.movements.add(
      _movement(
        id: 'm2',
        type: CategoryType.income,
        cents: 50000,
        categoryId: 'salary',
        date: DateTime(2026, 5, 3),
      ),
    );
    await viewModel.refresh();

    expect(viewModel.status, MoreStatus.data);
    expect(viewModel.data!.summary.income, const Money.fromCents(50000));
  });
}
