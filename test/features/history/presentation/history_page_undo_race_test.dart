import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/history_doubles.dart';
import 'history_page_harness.dart';

HistoryPageHarness _seededHarness() {
  final harness = HistoryPageHarness();
  harness.data.categoryRepository.categories
      .add(historyCategory(id: 'food', name: 'Comida'));
  harness.data.accountRepository.accounts
      .add(historyAccount(id: 'a1', name: 'Efectivo'));
  harness.data.movementRepository.movements.addAll(<RegisteredMovement>[
    historyMovement(
      id: 'm1',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 1000,
      description: 'Uno',
    ),
    historyMovement(
      id: 'm2',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 2000,
      description: 'Dos',
    ),
  ]);
  return harness;
}

Future<void> _delete(WidgetTester tester, String id) async {
  await openActions(tester, id);
  await tester.tap(find.text('Eliminar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tocar Deshacer limpia el pendiente antes del cierre animado',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);
    await _delete(tester, 'm1');
    expect(find.byKey(const Key('history_row_m1')), findsNothing);

    await tester.tap(find.text('Deshacer'));
    expect(historyViewModel(tester).pendingDelete, isNull);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();

    expect(harness.data.movementRepository.deleteCalls, isEmpty);
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
  });

  testWidgets(
      'un router/TickerMode que sale durante la animación de Deshacer no '
      'confirma el borrado', (tester) async {
    final harness = _seededHarness();
    final ticker = ValueNotifier<bool>(true);
    addTearDown(ticker.dispose);
    await pumpHistory(
      tester,
      harness,
      wrapHome: (home) => ValueListenableBuilder<bool>(
        valueListenable: ticker,
        builder: (context, enabled, _) => TickerMode(
          enabled: enabled,
          child: home,
        ),
      ),
    );
    await _delete(tester, 'm1');

    await tester.tap(find.text('Deshacer'));
    ticker.value = false;
    await tester.pump();
    await tester.pumpAndSettle();

    expect(harness.data.movementRepository.deleteCalls, isEmpty);
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
  });

  testWidgets('el temporizador que vence justo después de Deshacer no borra',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);
    await _delete(tester, 'm1');

    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();

    expect(harness.data.movementRepository.deleteCalls, isEmpty);
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
  });

  testWidgets('el aviso reemplazado por uno nuevo no confirma el pendiente nuevo',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);
    await _delete(tester, 'm1');
    await _delete(tester, 'm2');

    expect(harness.data.movementRepository.deleteCalls, <String>['m1']);
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();

    expect(harness.data.movementRepository.deleteCalls, <String>['m1']);
    expect(find.byKey(const Key('history_row_m2')), findsOneWidget);
    expect(find.byKey(const Key('history_row_m1')), findsNothing);
  });

  testWidgets(
      'un cierre con motivo hide no confirma el borrado pendiente',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);
    await _delete(tester, 'm1');

    final scaffold = tester.element(find.byType(Scaffold).first);
    ScaffoldMessenger.of(scaffold)
        .hideCurrentSnackBar(reason: SnackBarClosedReason.hide);
    await tester.pumpAndSettle();

    expect(harness.data.movementRepository.deleteCalls, isEmpty);
  });

  testWidgets(
      'recargar la lista tras editar con un borrado pendiente no lo confirma',
      (tester) async {
    final harness = _seededHarness();
    harness.editHandler = (id) async => true;
    await pumpHistory(tester, harness);
    await _delete(tester, 'm1');

    await tester.tap(find.byKey(const Key('history_row_m2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();

    expect(harness.data.movementRepository.deleteCalls, isEmpty);
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
  });
}
