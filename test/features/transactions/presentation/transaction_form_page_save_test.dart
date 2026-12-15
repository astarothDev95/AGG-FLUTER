import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/transactions/domain/models/saved_transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/transaction_doubles.dart';
import 'transaction_form_harness.dart';
import 'transaction_form_page_harness.dart';

Future<TransactionFormHarness> _harness() async {
  final harness = TransactionFormHarness();
  harness.categories.categories.addAll(<Category>[
    transactionCategory(id: 'e1', name: 'Comida'),
  ]);
  harness.accounts.accounts.add(
    transactionAccount(id: 'a1', name: 'Efectivo'),
  );
  return harness;
}

void main() {
  testWidgets('valida el monto en pantalla y conserva lo escrito',
      (tester) async {
    final harness = await _harness();
    await pumpTransactionForm(tester, harness);
    await fillValidForm(tester, amount: '0');
    await ensureAndTap(
      tester,
      find.byKey(const Key('transaction_save_button')),
    );

    expect(
      find.text(
        'Ingresá un monto mayor que cero con hasta dos decimales.',
      ),
      findsOneWidget,
    );
    expect(find.text('0'), findsOneWidget);
    expect(harness.movements.registerCalls, isEmpty);
  });

  testWidgets('guardar sin cuenta muestra el error y conserva lo escrito',
      (tester) async {
    final harness = await _harness();
    await pumpTransactionForm(tester, harness);
    await fillValidForm(tester, amount: '99,99', accountId: null);

    await ensureAndTap(
      tester,
      find.byKey(const Key('transaction_save_button')),
    );

    expect(find.text('Seleccioná una cuenta.'), findsOneWidget);
    expect(find.text('99,99'), findsOneWidget);
    expect(harness.movements.registerCalls, isEmpty);
  });

  testWidgets(
      'si falla el guardado muestra el mensaje base con el remoto y conserva '
      'todos los valores', (tester) async {
    final harness = await _harness();
    harness.movements.registerFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    await pumpTransactionForm(tester, harness);
    await fillValidForm(tester);
    await tester.enterText(
      find.byKey(const Key('transaction_description_field')),
      'Cena',
    );
    await tester.pumpAndSettle();

    await ensureAndTap(
      tester,
      find.byKey(const Key('transaction_save_button')),
    );

    expect(
      find.text(
        'No se pudo guardar. Tus cambios siguen aquí; intentá de nuevo. '
        '${RemoteFailure.unreachableMessage}',
      ),
      findsOneWidget,
    );
    expect(find.text('100,50'), findsOneWidget);
    expect(find.text('Cena'), findsOneWidget);
    expect(find.text('Efectivo'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
  });

  testWidgets(
      'muestra Guardando…, bloquea el doble envío y al terminar vuelve con '
      'resultado true avisando el guardado', (tester) async {
    final harness = await _harness();
    final gate = Completer<void>();
    harness.movements.registerGate = gate;
    var savedCallbacks = 0;
    final savedTransactions = <SavedTransaction>[];
    final app = await pumpTransactionForm(
      tester,
      harness,
      onSaved: (saved) {
        savedCallbacks++;
        savedTransactions.add(saved);
      },
    );
    await fillValidForm(tester);

    await tester.ensureVisible(find.byKey(const Key('transaction_save_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transaction_save_button')));
    await tester.pump();

    expect(find.text('Guardando…'), findsOneWidget);
    expect(find.text('Guardar'), findsNothing);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('transaction_save_button')),
    );
    expect(button.onPressed, isNull);
    expect(harness.movements.registerCalls, hasLength(1));

    gate.complete();
    await tester.pumpAndSettle();

    expect(savedCallbacks, 1);
    expect(savedTransactions.single.movement.categoryId, 'e1');
    expect(savedTransactions.single.previous, isNull);
    expect(app.results, <bool?>[true]);
    expect(find.byKey(const Key('open_transaction_form')), findsOneWidget);
    expect(find.text('Nueva transacción'), findsNothing);
    expect(harness.movements.registerCalls, hasLength(1));
  });

  testWidgets('en edición informa el movimiento guardado y el anterior',
      (tester) async {
    final harness = await _harness();
    harness.movements.movements.add(
      transactionMovement(
        id: 'm9',
        categoryId: 'e1',
        type: CategoryType.expense,
        cents: 1000,
        accountId: 'a1',
      ),
    );
    final savedTransactions = <SavedTransaction>[];
    final app = await pumpTransactionForm(
      tester,
      harness,
      movementId: 'm9',
      onSaved: savedTransactions.add,
    );

    await tester.enterText(
      find.byKey(const Key('transaction_amount_field')),
      '20,50',
    );
    await tester.pumpAndSettle();
    await ensureAndTap(
      tester,
      find.byKey(const Key('transaction_save_button')),
    );

    expect(savedTransactions, hasLength(1));
    expect(savedTransactions.single.movement.id, 'm9');
    expect(savedTransactions.single.movement.amount.cents, 2050);
    expect(savedTransactions.single.previous?.amount.cents, 1000);
    expect(app.results, <bool?>[true]);
  });
}
