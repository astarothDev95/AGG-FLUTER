import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/history/presentation/value/spanish_month.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/history_doubles.dart';
import 'history_page_harness.dart';

void main() {
  testWidgets(
      'muestra carga, luego título, filas con insignia, cuenta, fecha, monto '
      'con signo y color, y agrupación por mes', (tester) async {
    final harness = HistoryPageHarness();
    final gate = Completer<void>();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    harness.data.movementRepository.getAllGate = gate;
    harness.data.categoryRepository.categories.addAll(<Category>[
      historyCategory(id: 'food', name: 'Comida'),
      historyCategory(
        id: 'salary',
        name: 'Sueldo',
        type: CategoryType.income,
        iconKey: CategoryIcon.salary,
        colour: 0xFF2E9E57,
      ),
    ]);
    harness.data.accountRepository.accounts
        .add(historyAccount(id: 'a1', name: 'Efectivo'));
    harness.data.movementRepository.movements
        .addAll(<RegisteredMovement>[
      historyMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 1500,
        description: 'Almuerzo',
        accountId: 'a1',
        date: today,
      ),
      historyMovement(
        id: 'm2',
        categoryId: 'salary',
        type: CategoryType.income,
        cents: 100000,
        accountId: 'a1',
        date: DateTime(2025, 12, 3),
      ),
    ]);

    await pumpHistory(tester, harness, settle: false);
    expect(find.byKey(const Key('history_loading')), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.text('Historial'), findsOneWidget);
    expect(find.byKey(const Key('history_category_filter_icon')),
        findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
    expect(find.text('Ingresos'), findsOneWidget);
    expect(find.text('Egresos'), findsOneWidget);

    expect(find.text('Almuerzo'), findsOneWidget);
    expect(find.text('Sueldo'), findsOneWidget);
    expect(find.text('Efectivo'), findsNWidgets(2));
    expect(find.text('3 dic'), findsOneWidget);
    expect(
      find.text('Hoy, ${today.day} ${spanishMonthAbbreviations[today.month - 1]}'),
      findsOneWidget,
    );
    expect(find.text('diciembre 2025'), findsOneWidget);
    expect(find.byIcon(Icons.restaurant_rounded), findsOneWidget);
    expect(find.byIcon(Icons.work_rounded), findsOneWidget);

    final expenseText = tester.widget<Text>(find.text(r'- $15.00'));
    expect(expenseText.style?.color, const AggColors.light().expense);
    final incomeText = tester.widget<Text>(find.text(r'+ $1,000.00'));
    expect(incomeText.style?.color, const AggColors.light().income);
  });

  testWidgets('sin movimientos muestra el vacío sin filtros', (tester) async {
    final harness = HistoryPageHarness();
    await pumpHistory(tester, harness);

    expect(find.text('Todavía no hay transacciones.'), findsOneWidget);
    expect(find.byKey(const Key('history_clear_filters')), findsNothing);
  });

  testWidgets('error remoto muestra mensaje y Reintentar recupera',
      (tester) async {
    final harness = HistoryPageHarness();
    harness.data.movementRepository.getAllFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    harness.data.movementRepository.movements.add(
      historyMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 1500,
      ),
    );
    await pumpHistory(tester, harness);

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    await tester.tap(find.byKey(const Key('history_retry_button')));
    await tester.pumpAndSettle();

    expect(harness.data.movementRepository.getAllCalls, 2);
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
  });

  testWidgets('se lee en tema oscuro sin excepciones', (tester) async {
    final harness = HistoryPageHarness();
    harness.data.categoryRepository.categories
        .add(historyCategory(id: 'food', name: 'Comida'));
    harness.data.movementRepository.movements.add(
      historyMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 1500,
        description: 'Almuerzo',
      ),
    );
    await pumpHistory(tester, harness, theme: AggTheme.dark());

    expect(find.text('Historial'), findsOneWidget);
    expect(find.text('Almuerzo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
