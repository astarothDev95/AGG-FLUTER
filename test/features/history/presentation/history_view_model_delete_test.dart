import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/history/presentation/view_models/history_event.dart';
import 'package:agg/features/history/presentation/view_models/history_view_model.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/history_doubles.dart';

HistoryHarness _harnessWithTwoMovements() {
  final harness = HistoryHarness();
  harness.movementRepository.movements.addAll(<RegisteredMovement>[
    historyMovement(
      id: 'm1',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 1000,
    ),
    historyMovement(
      id: 'm2',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 2000,
    ),
  ]);
  return harness;
}

void main() {
  test('eliminar oculta la fila y Deshacer la restaura sin escritura remota',
      () async {
    final harness = _harnessWithTwoMovements();
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await viewModel.requestDelete('m1');
    expect(
      viewModel.visibleMovements.map((movement) => movement.id),
      <String>['m2'],
    );
    expect(viewModel.pendingDelete?.movementId, 'm1');
    expect(viewModel.pendingDelete?.token, isNotNull);

    final token = viewModel.pendingDelete!.token;
    final result = await viewModel.completeDelete(token, undo: true);

    expect(result, isFalse);
    expect(viewModel.pendingDelete, isNull);
    expect(
      viewModel.visibleMovements.map((movement) => movement.id),
      <String>['m1', 'm2'],
    );
    expect(harness.movementRepository.deleteCalls, isEmpty);
    expect(harness.movementRepository.getAllCalls, 1);
  });

  test('cerrar el aviso elimina en remoto, recarga la lista y avisa a Inicio',
      () async {
    final harness = _harnessWithTwoMovements();
    var dataChangedCalls = 0;
    final viewModel = harness.buildViewModel(
      onDataChanged: () => dataChangedCalls++,
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await viewModel.requestDelete('m1');
    final token = viewModel.pendingDelete!.token;
    final result = await viewModel.completeDelete(token, undo: false);

    expect(result, isTrue);
    expect(viewModel.pendingDelete, isNull);
    expect(harness.movementRepository.deleteCalls, <String>['m1']);
    expect(harness.movementRepository.getAllCalls, 2);
    expect(dataChangedCalls, 1);
    expect(
      viewModel.visibleMovements.map((movement) => movement.id),
      <String>['m2'],
    );
  });

  test('si el borrado remoto falla restaura la fila y emite el error',
      () async {
    final harness = _harnessWithTwoMovements();
    harness.movementRepository.deleteFailures.add(Exception('sin red'));
    var dataChangedCalls = 0;
    final viewModel = harness.buildViewModel(
      onDataChanged: () => dataChangedCalls++,
    );
    final events = <HistoryEvent>[];
    final subscription = viewModel.events.listen(events.add);
    addTearDown(subscription.cancel);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await viewModel.requestDelete('m1');
    final token = viewModel.pendingDelete!.token;
    final result = await viewModel.completeDelete(token, undo: false);
    await Future<void>.delayed(Duration.zero);

    expect(result, isFalse);
    expect(viewModel.pendingDelete, isNull);
    expect(
      viewModel.visibleMovements.map((movement) => movement.id),
      <String>['m1', 'm2'],
    );
    expect(harness.movementRepository.deleteCalls, <String>['m1']);
    expect(harness.movementRepository.getAllCalls, 1);
    expect(dataChangedCalls, 0);
    expect(events, hasLength(1));
    expect(
      (events.single as HistoryErrorMessage).message,
      'No se pudo eliminar la transacción. Volvé a intentarlo.',
    );
  });

  test('una nueva eliminación confirma la anterior y sólo queda una pendiente',
      () async {
    final harness = _harnessWithTwoMovements();
    var dataChangedCalls = 0;
    final viewModel = harness.buildViewModel(
      onDataChanged: () => dataChangedCalls++,
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await viewModel.requestDelete('m1');
    final firstToken = viewModel.pendingDelete!.token;
    await viewModel.requestDelete('m2');
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.pendingDelete?.movementId, 'm2');
    expect(viewModel.pendingDelete?.token, isNot(firstToken));
    expect(harness.movementRepository.deleteCalls, <String>['m1']);
    expect(viewModel.visibleMovements, isEmpty);

    await viewModel.completeDelete(firstToken, undo: true);
    expect(harness.movementRepository.deleteCalls, <String>['m1']);

    final secondToken = viewModel.pendingDelete!.token;
    await viewModel.completeDelete(secondToken, undo: false);

    expect(harness.movementRepository.deleteCalls, <String>['m1', 'm2']);
    expect(dataChangedCalls, 2);
    expect(viewModel.visibleMovements, isEmpty);
  });

  test('salir de la pantalla con una eliminación pendiente la confirma',
      () async {
    final harness = _harnessWithTwoMovements();
    final viewModel = harness.buildViewModel();
    await viewModel.load();

    await viewModel.requestDelete('m1');
    viewModel.dispose();
    await Future<void>.delayed(Duration.zero);

    expect(harness.movementRepository.deleteCalls, <String>['m1']);
  });
}
