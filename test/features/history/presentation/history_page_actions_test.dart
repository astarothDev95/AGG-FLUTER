import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/history_doubles.dart';
import 'history_page_harness.dart';

HistoryPageHarness _seededHarness() {
  final harness = HistoryPageHarness();
  harness.data.categoryRepository.categories.addAll(<Category>[
    historyCategory(id: 'food', name: 'Comida'),
    historyCategory(
      id: 'salary',
      name: 'Sueldo',
      type: CategoryType.income,
      iconKey: CategoryIcon.salary,
    ),
  ]);
  harness.data.accountRepository.accounts
      .add(historyAccount(id: 'a1', name: 'Efectivo'));
  harness.data.movementRepository.movements.addAll(<RegisteredMovement>[
    historyMovement(
      id: 'm1',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 1500,
      description: 'Almuerzo',
      date: DateTime(2025, 12, 3),
    ),
    historyMovement(
      id: 'm2',
      categoryId: 'salary',
      type: CategoryType.income,
      cents: 100000,
      description: 'Aguinaldo',
      date: DateTime(2025, 12, 20),
    ),
  ]);
  return harness;
}

void main() {
  testWidgets('tocar la fila o «Editar» abre la edición y recarga si vuelve true',
      (tester) async {
    final harness = _seededHarness();
    final edited = <String>[];
    harness.editHandler = (id) async {
      edited.add(id);
      return id == 'm2';
    };
    await pumpHistory(tester, harness);

    await tester.tap(find.byKey(const Key('history_row_m1')));
    await tester.pumpAndSettle();
    expect(edited, <String>['m1']);
    expect(harness.data.movementRepository.getAllCalls, 1);

    await openActions(tester, 'm1');
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(edited, <String>['m1', 'm1']);

    await tester.tap(find.byKey(const Key('history_row_m2')));
    await tester.pumpAndSettle();
    expect(edited.last, 'm2');
    expect(harness.data.movementRepository.getAllCalls, 2);
    expect(harness.dataChangedCalls, 1);
  });

  testWidgets('eliminar oculta la fila y Deshacer la restaura sin borrar',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);

    await openActions(tester, 'm1');
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('history_row_m1')), findsNothing);
    expect(
      find.text('Transacción oculta. Se eliminará al cerrar este aviso.'),
      findsOneWidget,
    );
    expect(find.text('Deshacer'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
    expect(harness.data.movementRepository.deleteCalls, isEmpty);
    expect(harness.data.movementRepository.getAllCalls, 1);
  });

  testWidgets(
      'cerrar el aviso elimina en remoto, recarga la lista y avisa a Inicio',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);

    await openActions(tester, 'm1');
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m1')), findsNothing);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(harness.data.movementRepository.deleteCalls, <String>['m1']);
    expect(harness.data.movementRepository.getAllCalls, 2);
    expect(harness.dataChangedCalls, 1);
    expect(find.byKey(const Key('history_row_m1')), findsNothing);
    expect(find.byKey(const Key('history_row_m2')), findsOneWidget);
  });

  testWidgets('un borrado remoto fallido restaura la fila y muestra el error',
      (tester) async {
    final harness = _seededHarness();
    harness.data.movementRepository.deleteFailures.add(Exception('sin red'));
    await pumpHistory(tester, harness);

    await openActions(tester, 'm1');
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m1')), findsNothing);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
    expect(
      find.text('No se pudo eliminar la transacción. Volvé a intentarlo.'),
      findsOneWidget,
    );
    expect(harness.data.movementRepository.getAllCalls, 1);
    expect(harness.dataChangedCalls, 0);
  });

  testWidgets('salir de la pantalla con un borrado pendiente lo confirma',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);

    await openActions(tester, 'm1');
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m1')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(harness.data.movementRepository.deleteCalls, <String>['m1']);
  });
}
