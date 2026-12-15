import 'dart:async';

import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/history/presentation/view_models/history_view_model.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/history_doubles.dart';

void main() {
  test(
      'refresh conserva los datos visibles mientras recarga y aplica el '
      'resultado nuevo', () async {
    final harness = HistoryHarness();
    harness.movementRepository.movements.addAll(<RegisteredMovement>[
      historyMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 1000,
        date: DateTime(2026, 5, 1),
      ),
    ]);
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.status, HistoryStatus.data);

    harness.movementRepository.movements.add(
      historyMovement(
        id: 'm2',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 2000,
        date: DateTime(2026, 5, 2),
      ),
    );
    final gate = Completer<void>();
    harness.movementRepository.getAllGate = gate;
    final refreshing = viewModel.refresh();

    expect(viewModel.status, HistoryStatus.data);
    expect(
      viewModel.visibleMovements.map((movement) => movement.id),
      <String>['m1'],
    );
    expect(harness.movementRepository.getAllCalls, 2);

    gate.complete();
    await refreshing;
    expect(viewModel.status, HistoryStatus.data);
    expect(
      viewModel.visibleMovements.map((movement) => movement.id),
      <String>['m2', 'm1'],
    );
  });
}
