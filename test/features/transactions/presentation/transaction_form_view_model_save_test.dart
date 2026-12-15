import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/transaction_doubles.dart';
import 'transaction_form_harness.dart';

Future<TransactionFormHarness> _loadedHarness() async {
  final harness = TransactionFormHarness();
  harness.categories.categories.addAll(<Category>[
    transactionCategory(id: 'e1', name: 'Comida', type: CategoryType.expense),
    transactionCategory(id: 'i1', name: 'Sueldo', type: CategoryType.income),
  ]);
  harness.accounts.accounts.add(
    transactionAccount(id: 'a1', name: 'Efectivo'),
  );
  return harness;
}

void main() {
  test('guarda un movimiento nuevo con Money exacto, fecha y descripción',
      () async {
    final harness = await _loadedHarness();
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.setAmount('123,45');
    viewModel.setCategory('e1');
    viewModel.setAccount('a1');
    viewModel.setDescription('  Almuerzo  ');
    viewModel.setDate(DateTime(2026, 5, 20, 14, 30));

    expect(await viewModel.save(), isTrue);
    expect(viewModel.isSaving, isFalse);
    final call = harness.movements.registerCalls.single;
    expect(call['amount'], const Money.fromCents(12345));
    expect(call['categoryId'], 'e1');
    expect(call['accountId'], 'a1');
    expect(call['type'], CategoryType.expense);
    expect(call['description'], 'Almuerzo');
    expect(call['date'], DateTime(2026, 5, 20));
  });

  test('una descripción en blanco se guarda como nula', () async {
    final harness = await _loadedHarness();
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.setAmount('10');
    viewModel.setCategory('e1');
    viewModel.setAccount('a1');
    viewModel.setDescription('   ');

    expect(await viewModel.save(), isTrue);
    expect(harness.movements.registerCalls.single['description'], isNull);
  });

  test('en edición actualiza por id sin crear un movimiento nuevo', () async {
    final harness = await _loadedHarness();
    harness.movements.movements.add(
      transactionMovement(
        id: 'm9',
        categoryId: 'e1',
        type: CategoryType.expense,
        cents: 1000,
        accountId: 'a1',
      ),
    );
    final viewModel = harness.buildViewModel(movementId: 'm9');
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.setAmount('20.50');

    expect(await viewModel.save(), isTrue);
    expect(harness.movements.registerCalls, isEmpty);
    expect(harness.movements.updateCalls.single['id'], 'm9');
    expect(
      harness.movements.updateCalls.single['amount'],
      const Money.fromCents(2050),
    );
  });

  test('falla al guardar conserva todo lo escrito y muestra el mensaje',
      () async {
    final harness = await _loadedHarness();
    harness.movements.registerFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.setAmount('99,99');
    viewModel.setCategory('e1');
    viewModel.setAccount('a1');
    viewModel.setDescription('Cena');
    viewModel.setDate(DateTime(2026, 5, 21));

    expect(await viewModel.save(), isFalse);

    expect(viewModel.isSaving, isFalse);
    expect(
      viewModel.errorMessage,
      'No se pudo guardar. Tus cambios siguen aquí; intentá de nuevo. '
      '${RemoteFailure.unreachableMessage}',
    );
    expect(viewModel.amount, '99,99');
    expect(viewModel.categoryId, 'e1');
    expect(viewModel.accountId, 'a1');
    expect(viewModel.description, 'Cena');
    expect(viewModel.date, DateTime(2026, 5, 21));
    expect(harness.movements.registerCalls, hasLength(1));

    expect(await viewModel.save(), isTrue);
    expect(viewModel.errorMessage, isNull);
    expect(harness.movements.registerCalls, hasLength(2));
  });

  test('un fallo sin mensaje remoto usa solo el mensaje base', () async {
    final harness = await _loadedHarness();
    harness.movements.registerFailures.add(StateError('boom'));
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.setAmount('10');
    viewModel.setCategory('e1');
    viewModel.setAccount('a1');

    expect(await viewModel.save(), isFalse);
    expect(
      viewModel.errorMessage,
      'No se pudo guardar. Tus cambios siguen aquí; intentá de nuevo.',
    );
  });

  test('bloquea el doble envío mientras está guardando', () async {
    final harness = await _loadedHarness();
    final gate = Completer<void>();
    harness.movements.registerGate = gate;
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.setAmount('10');
    viewModel.setCategory('e1');
    viewModel.setAccount('a1');

    final first = viewModel.save();
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.isSaving, isTrue);
    expect(await viewModel.save(), isFalse);
    expect(harness.movements.registerCalls, hasLength(1));

    gate.complete();
    expect(await first, isTrue);
    expect(viewModel.isSaving, isFalse);
  });
}
