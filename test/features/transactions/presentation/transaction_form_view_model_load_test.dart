import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/transactions/presentation/view_models/transaction_form_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/transaction_doubles.dart';
import 'transaction_form_harness.dart';

void main() {
  test('expone carga, luego datos, uso, cuentas y la fecha calendario de hoy',
      () async {
    final harness = TransactionFormHarness();
    final gate = Completer<void>();
    harness.categories.getAllGate = gate;
    harness.categories.categories.add(
      transactionCategory(id: 'c1', name: 'Comida'),
    );
    harness.accounts.accounts.add(
      transactionAccount(id: 'a1', name: 'Efectivo'),
    );
    harness.movements.movements.add(
      transactionMovement(
        id: 'm1',
        categoryId: 'c1',
        type: CategoryType.expense,
        cents: 100,
      ),
    );
    final viewModel = harness.buildViewModel(
      now: () => DateTime(2026, 5, 20, 18, 45),
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.status, TransactionFormStatus.loading);
    final pending = viewModel.load();
    expect(viewModel.status, TransactionFormStatus.loading);

    gate.complete();
    await pending;

    expect(viewModel.status, TransactionFormStatus.data);
    expect(viewModel.loadErrorMessage, isNull);
    expect(viewModel.categories.single.name, 'Comida');
    expect(viewModel.accounts.single.name, 'Efectivo');
    expect(viewModel.usageByCategoryId, <String, int>{'c1': 1});
    expect(viewModel.type, CategoryType.expense);
    expect(viewModel.date, DateTime(2026, 5, 20));
    expect(viewModel.isEditing, isFalse);
  });

  test('un fallo remoto muestra mensaje y el reintento vuelve a datos',
      () async {
    final harness = TransactionFormHarness();
    harness.categories.getAllFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, TransactionFormStatus.error);
    expect(viewModel.loadErrorMessage, RemoteFailure.unreachableMessage);

    await viewModel.load();

    expect(viewModel.status, TransactionFormStatus.data);
    expect(viewModel.loadErrorMessage, isNull);
    expect(harness.categories.getAllCalls, 2);
  });

  test('en edición carga el movimiento por id, y falla si ya no existe',
      () async {
    final harness = TransactionFormHarness();
    harness.categories.categories.addAll(<Category>[
      transactionCategory(id: 'c1', name: 'Sueldo', type: CategoryType.income),
    ]);
    harness.accounts.accounts.add(
      transactionAccount(id: 'a1', name: 'Efectivo'),
    );
    harness.movements.movements.add(
      transactionMovement(
        id: 'm9',
        categoryId: 'c1',
        type: CategoryType.income,
        cents: 250075,
        accountId: 'a1',
        description: 'Aguinaldo',
        date: DateTime(2026, 4, 17),
      ),
    );
    final viewModel = harness.buildViewModel(movementId: 'm9');
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.isEditing, isTrue);
    expect(viewModel.status, TransactionFormStatus.data);
    expect(viewModel.type, CategoryType.income);
    expect(viewModel.amount, '2500.75');
    expect(viewModel.categoryId, 'c1');
    expect(viewModel.accountId, 'a1');
    expect(viewModel.date, DateTime(2026, 4, 17));
    expect(viewModel.description, 'Aguinaldo');
  });

  test('en edición un id inexistente queda en error y el reintento recupera',
      () async {
    final harness = TransactionFormHarness();
    final viewModel = harness.buildViewModel(movementId: 'm9');
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, TransactionFormStatus.error);
    expect(viewModel.loadErrorMessage, 'La transacción ya no existe.');

    harness.movements.movements.add(
      transactionMovement(
        id: 'm9',
        categoryId: 'c1',
        type: CategoryType.expense,
        cents: 1500,
      ),
    );
    await viewModel.load();

    expect(viewModel.status, TransactionFormStatus.data);
    expect(viewModel.amount, '15.00');
  });

  test('un fallo remoto de cuentas también ofrece reintento', () async {
    final harness = TransactionFormHarness();
    harness.accounts.getAllFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, TransactionFormStatus.error);
    expect(viewModel.loadErrorMessage, RemoteFailure.unreachableMessage);

    await viewModel.load();

    expect(viewModel.status, TransactionFormStatus.data);
    expect(harness.accounts.getAllCalls, 2);
  });

  test('sin categorías ni cuentas queda en estado de datos vacío honesto',
      () async {
    final harness = TransactionFormHarness();
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, TransactionFormStatus.data);
    expect(viewModel.categories, isEmpty);
    expect(viewModel.accounts, isEmpty);
    expect(viewModel.quickCategories, isEmpty);
  });
}
