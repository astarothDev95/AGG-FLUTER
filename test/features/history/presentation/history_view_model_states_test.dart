import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/history/presentation/view_models/history_view_model.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/history_doubles.dart';

void main() {
  test('carga remota: loading, datos, meses descendentes y fechas descendentes',
      () async {
    final harness = HistoryHarness();
    final gate = Completer<void>();
    harness.movementRepository.getAllGate = gate;
    harness.movementRepository.movements.addAll(<RegisteredMovement>[
      historyMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 20050,
        date: DateTime(2026, 11, 2),
      ),
      historyMovement(
        id: 'm2',
        categoryId: 'salary',
        type: CategoryType.income,
        cents: 100000,
        date: DateTime(2026, 12, 3),
      ),
      historyMovement(
        id: 'm3',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 1500,
        date: DateTime(2026, 12, 20),
      ),
    ]);
    harness.categoryRepository.categories.addAll(<Category>[
      historyCategory(id: 'food', name: 'Comida'),
      historyCategory(
        id: 'salary',
        name: 'Sueldo',
        type: CategoryType.income,
        iconKey: CategoryIcon.salary,
      ),
    ]);
    harness.accountRepository.accounts
        .add(historyAccount(id: 'a1', name: 'Efectivo'));
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);

    final loading = viewModel.load();
    expect(viewModel.status, HistoryStatus.loading);
    gate.complete();
    await loading;

    expect(viewModel.status, HistoryStatus.data);
    expect(viewModel.movements, hasLength(3));
    expect(viewModel.categories, hasLength(2));
    expect(viewModel.accounts, hasLength(1));
    expect(harness.movementRepository.getAllCalls, 1);
    expect(harness.categoryRepository.getAllCalls, 1);
    expect(harness.accountRepository.getAllCalls, 1);

    final months = viewModel.months;
    expect(months, hasLength(2));
    expect(months[0].month, DateTime(2026, 12));
    expect(
      months[0].movements.map((movement) => movement.id),
      <String>['m3', 'm2'],
    );
    expect(months[1].month, DateTime(2026, 11));
    expect(months[1].movements.single.id, 'm1');
  });

  test('estado vacío sin filtros y con filtros sin resultados', () async {
    final harness = HistoryHarness();
    harness.movementRepository.movements.add(
      historyMovement(
        id: 'm1',
        categoryId: 'salary',
        type: CategoryType.income,
        cents: 100000,
      ),
    );
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, HistoryStatus.data);
    expect(viewModel.emptyMessage, 'Todavía no hay transacciones.');

    viewModel.setType(CategoryType.expense);
    expect(viewModel.status, HistoryStatus.empty);
    expect(viewModel.isEmpty, isTrue);
    expect(viewModel.emptyMessage, 'No hay transacciones para estos filtros.');
    expect(viewModel.hasFilters, isTrue);
  });

  test('sin movimientos remotos queda vacío sin filtros', () async {
    final harness = HistoryHarness();
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HistoryStatus.empty);
    expect(viewModel.visibleMovements, isEmpty);
    expect(viewModel.emptyMessage, 'Todavía no hay transacciones.');
    expect(viewModel.hasFilters, isFalse);
  });

  test('filtros por tipo, categoría y rango de fechas, y limpiar filtros',
      () async {
    final harness = HistoryHarness();
    harness.categoryRepository.categories.addAll(<Category>[
      historyCategory(id: 'food', name: 'Comida'),
      historyCategory(
        id: 'salary',
        name: 'Sueldo',
        type: CategoryType.income,
      ),
    ]);
    harness.movementRepository.movements.addAll(<RegisteredMovement>[
      historyMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 1000,
        date: DateTime(2026, 5, 1),
      ),
      historyMovement(
        id: 'm2',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 2000,
        date: DateTime(2026, 5, 20),
      ),
      historyMovement(
        id: 'm3',
        categoryId: 'salary',
        type: CategoryType.income,
        cents: 3000,
        date: DateTime(2026, 5, 10),
      ),
    ]);
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    viewModel.setType(CategoryType.income);
    expect(viewModel.visibleMovements.map((movement) => movement.id),
        <String>['m3']);

    viewModel.setType(null);
    viewModel.setCategory('food');
    expect(viewModel.visibleMovements.map((movement) => movement.id),
        <String>['m2', 'm1']);

    viewModel.setCategory(null);
    expect(
      viewModel.setDateRange(DateTime(2026, 5, 10), DateTime(2026, 5, 20)),
      isTrue,
    );
    expect(viewModel.visibleMovements.map((movement) => movement.id),
        <String>['m2', 'm3']);

    viewModel.clearFilters();
    expect(viewModel.hasFilters, isFalse);
    expect(viewModel.filter.type, isNull);
    expect(viewModel.filter.categoryId, isNull);
    expect(viewModel.filter.from, isNull);
    expect(viewModel.filter.to, isNull);
    expect(viewModel.visibleMovements, hasLength(3));
  });

  test('rango inválido o incompleto se rechaza sin cambiar el filtro',
      () async {
    final harness = HistoryHarness();
    final viewModel = harness.buildViewModel();
    final events = <HistoryEvent>[];
    final subscription = viewModel.events.listen(events.add);
    addTearDown(subscription.cancel);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    expect(
      viewModel.setDateRange(DateTime(2026, 5, 20), DateTime(2026, 5, 10)),
      isFalse,
    );
    expect(
      viewModel.setDateRange(DateTime(2026, 5, 20), null),
      isFalse,
    );
    expect(viewModel.hasFilters, isFalse);

    await Future<void>.delayed(Duration.zero);
    expect(events, hasLength(1));
    final error = events.single as HistoryErrorMessage;
    expect(
      error.message,
      'La fecha inicial no puede ser posterior a la final.',
    );
  });

  test('error remoto y reintento vuelven a consultar el servicio', () async {
    final harness = HistoryHarness();
    harness.movementRepository.getAllFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    harness.movementRepository.movements.add(
      historyMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 1000,
      ),
    );
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, HistoryStatus.error);
    expect(viewModel.errorMessage, RemoteFailure.unreachableMessage);

    await viewModel.load();
    expect(viewModel.status, HistoryStatus.data);
    expect(harness.movementRepository.getAllCalls, 2);
  });
}
