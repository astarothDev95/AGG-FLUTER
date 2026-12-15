import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/transaction_doubles.dart';
import 'transaction_form_harness.dart';

Future<TransactionFormHarness> _harnessWithAccount() async {
  final harness = TransactionFormHarness();
  harness.categories.categories.add(
    transactionCategory(id: 'e1', name: 'Comida', type: CategoryType.expense),
  );
  harness.accounts.accounts.add(
    transactionAccount(id: 'a1', name: 'Efectivo'),
  );
  return harness;
}

void main() {
  test('crea la categoría remota del tipo actual y la selecciona', () async {
    final harness = await _harnessWithAccount();
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.setType(CategoryType.income);

    final created = await viewModel.createCategory(
      name: '  Sueldo extra  ',
      iconKey: CategoryIcon.salary,
      colour: 0xFF42A5F5,
    );

    expect(created, isTrue);
    expect(harness.categories.createCalls.single, <String, Object?>{
      'name': 'Sueldo extra',
      'type': CategoryType.income,
      'iconKey': CategoryIcon.salary,
      'colour': 0xFF42A5F5,
    });
    expect(viewModel.categoryId, 'category-new-1');
    expect(viewModel.categories.last.name, 'Sueldo extra');
    expect(viewModel.categories.last.type, CategoryType.income);
    expect(viewModel.categoryDialogError, isNull);
  });

  test('rechaza una categoría sin nombre sin llamar al servicio', () async {
    final harness = await _harnessWithAccount();
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final created = await viewModel.createCategory(
      name: '   ',
      iconKey: CategoryIcon.food,
      colour: 0xFFF5A623,
    );

    expect(created, isFalse);
    expect(harness.categories.createCalls, isEmpty);
    expect(
      viewModel.categoryDialogError,
      'Ingresá un nombre para la categoría.',
    );
  });

  test('un fallo remoto al crear categoría informa y no la selecciona',
      () async {
    final harness = await _harnessWithAccount();
    harness.categories.createFailures.add(
      const RemoteFailure(RemoteFailure.inUseMessage),
    );
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final created = await viewModel.createCategory(
      name: 'Mascotas',
      iconKey: CategoryIcon.pets,
      colour: 0xFF008C5A,
    );

    expect(created, isFalse);
    expect(viewModel.categoryId, isNull);
    expect(
      viewModel.categoryDialogError,
      'No se pudo crear la categoría. Intentá de nuevo. '
      '${RemoteFailure.inUseMessage}',
    );
    expect(viewModel.isCreatingCategory, isFalse);
  });

  test('crea la cuenta remota con nombre recortado y la selecciona',
      () async {
    final harness = await _harnessWithAccount();
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final created = await viewModel.createAccount(name: '  Caja  ');

    expect(created, isTrue);
    expect(harness.accounts.createNames, <String>['Caja']);
    expect(viewModel.accountId, 'account-new-1');
    expect(viewModel.accounts.last.name, 'Caja');
    expect(viewModel.accountDialogError, isNull);
  });

  test('rechaza una cuenta sin nombre y un fallo remoto al crearla',
      () async {
    final harness = await _harnessWithAccount();
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    expect(await viewModel.createAccount(name: ' '), isFalse);
    expect(
      viewModel.accountDialogError,
      'Ingresá un nombre para la cuenta.',
    );
    expect(harness.accounts.createNames, isEmpty);

    harness.accounts.createFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    expect(await viewModel.createAccount(name: 'Tarjeta'), isFalse);
    expect(viewModel.accountId, isNull);
    expect(
      viewModel.accountDialogError,
      'No se pudo crear la cuenta. Intentá de nuevo. '
      '${RemoteFailure.unreachableMessage}',
    );
  });
}
