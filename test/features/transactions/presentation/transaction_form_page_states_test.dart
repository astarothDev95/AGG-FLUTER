import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/transaction_doubles.dart';
import 'transaction_form_harness.dart';
import 'transaction_form_page_harness.dart';

Future<TransactionFormHarness> _loadableHarness() async {
  final harness = TransactionFormHarness();
  harness.categories.categories.addAll(<Category>[
    transactionCategory(id: 'e1', name: 'Comida'),
    transactionCategory(id: 'e2', name: 'Transporte'),
    transactionCategory(id: 'e3', name: 'Ocio'),
    transactionCategory(id: 'e4', name: 'Servicios'),
    transactionCategory(id: 'e5', name: 'Otros', iconKey: CategoryIcon.other),
    transactionCategory(
      id: 'i1',
      name: 'Sueldo',
      type: CategoryType.income,
      iconKey: CategoryIcon.salary,
    ),
  ]);
  harness.accounts.accounts.add(
    transactionAccount(id: 'a1', name: 'Efectivo'),
  );
  return harness;
}

void main() {
  testWidgets('muestra carga, luego datos y la fecha de hoy', (tester) async {
    final harness = await _loadableHarness();
    final gate = Completer<void>();
    harness.categories.getAllGate = gate;

    await pumpTransactionForm(tester, harness, settle: false);
    expect(find.byKey(const Key('transaction_loading')), findsOneWidget);
    expect(find.text('Nueva transacción'), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsWidgets);
    expect(find.byKey(const Key('transaction_amount_field')), findsOneWidget);
    expect(find.byKey(const Key('transaction_date_field')), findsOneWidget);
    expect(find.textContaining('${DateTime.now().year}'), findsOneWidget);
    expect(find.text('Gasto'), findsOneWidget);
    expect(find.text('Ingreso'), findsOneWidget);
    expect(find.byKey(const Key('transaction_save_button')), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
  });

  testWidgets('ante un fallo de carga muestra mensaje y Reintentar recupera',
      (tester) async {
    final harness = await _loadableHarness();
    harness.categories.getAllFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );

    await pumpTransactionForm(tester, harness);

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.byKey(const Key('transaction_amount_field')), findsNothing);

    await tester.tap(find.byKey(const Key('transaction_retry_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('transaction_amount_field')), findsOneWidget);
    expect(find.text(RemoteFailure.unreachableMessage), findsNothing);
    expect(harness.categories.getAllCalls, 2);
  });

  testWidgets('el monto tiene prefijo \$ y teclado decimal', (tester) async {
    final harness = await _loadableHarness();
    await pumpTransactionForm(tester, harness);

    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('transaction_amount_field')),
        matching: find.byType(TextField),
      ),
    );
    expect(field.keyboardType, TextInputType.numberWithOptions(decimal: true));
    expect(field.decoration?.prefixText, r'$ ');
  });

  testWidgets('en edición muestra título, campos y quita categorías del otro tipo',
      (tester) async {
    final harness = await _loadableHarness();
    harness.movements.movements.add(
      transactionMovement(
        id: 'm9',
        categoryId: 'e1',
        type: CategoryType.expense,
        cents: 250075,
        accountId: 'a1',
        description: 'Aguinaldo',
        date: DateTime(2026, 4, 17),
      ),
    );

    await pumpTransactionForm(tester, harness, movementId: 'm9');

    expect(find.text('Editar transacción'), findsOneWidget);
    expect(find.text('2500.75'), findsOneWidget);
    expect(find.text('Aguinaldo'), findsOneWidget);
    expect(
      find.byKey(const Key('transaction_quick_category_e1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('transaction_quick_category_i1')),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('transaction_type_income')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('transaction_quick_category_i1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('transaction_quick_category_e1')),
      findsNothing,
    );
  });

  testWidgets('se lee en tema oscuro sin excepciones y con la paleta AGG',
      (tester) async {
    final harness = await _loadableHarness();
    await pumpTransactionForm(tester, harness, theme: AggTheme.dark());

    expect(find.text('Nueva transacción'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final context = tester.element(find.byKey(const Key('transaction_save_button')));
    expect(Theme.of(context).colorScheme.primary, const Color(0xFF9FD8B4));
  });
}
