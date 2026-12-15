import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/transaction_doubles.dart';
import 'transaction_form_harness.dart';

Future<void> _loadWithData(TransactionFormHarness harness) async {
  harness.categories.categories.addAll(<Category>[
    transactionCategory(
      id: 'e1',
      name: 'Comida',
      iconKey: CategoryIcon.food,
      type: CategoryType.expense,
    ),
    transactionCategory(
      id: 'e2',
      name: 'Transporte',
      iconKey: CategoryIcon.transport,
      type: CategoryType.expense,
    ),
    transactionCategory(
      id: 'e3',
      name: 'Ocio',
      iconKey: CategoryIcon.entertainment,
      type: CategoryType.expense,
    ),
    transactionCategory(
      id: 'e4',
      name: 'Otros',
      iconKey: CategoryIcon.other,
      type: CategoryType.expense,
    ),
    transactionCategory(
      id: 'e5',
      name: 'Compras',
      iconKey: CategoryIcon.shopping,
      type: CategoryType.expense,
      isDefault: false,
    ),
    transactionCategory(
      id: 'e6',
      name: 'Salud',
      iconKey: CategoryIcon.health,
      type: CategoryType.expense,
    ),
    transactionCategory(
      id: 'i1',
      name: 'Sueldo',
      iconKey: CategoryIcon.salary,
      type: CategoryType.income,
    ),
  ]);
  harness.accounts.accounts.add(
    transactionAccount(id: 'a1', name: 'Efectivo'),
  );
  harness.movements.movements.addAll(<RegisteredMovement>[
    transactionMovement(
      id: 'm1',
      categoryId: 'e1',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm2',
      categoryId: 'e1',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm3',
      categoryId: 'e2',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm4',
      categoryId: 'e2',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm5',
      categoryId: 'e2',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm6',
      categoryId: 'e3',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm7',
      categoryId: 'e5',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm8',
      categoryId: 'e5',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm9',
      categoryId: 'e5',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm10',
      categoryId: 'e5',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm11',
      categoryId: 'e4',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm12',
      categoryId: 'e4',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm13',
      categoryId: 'e4',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm14',
      categoryId: 'e4',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm15',
      categoryId: 'e4',
      type: CategoryType.expense,
      cents: 100,
    ),
    transactionMovement(
      id: 'm16',
      categoryId: 'e4',
      type: CategoryType.expense,
      cents: 100,
    ),
  ]);
}

void main() {
  test('ordena por uso, deja el catch-all OTHER al final y toma 4 rápidas',
      () async {
    final harness = TransactionFormHarness();
    await _loadWithData(harness);
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    expect(
      viewModel.orderedCategories.map((category) => category.id),
      <String>['e5', 'e2', 'e1', 'e3', 'e6', 'e4'],
    );
    expect(
      viewModel.quickCategories.map((category) => category.id),
      <String>['e5', 'e2', 'e1', 'e3'],
    );

    viewModel.setType(CategoryType.income);
    expect(
      viewModel.orderedCategories.map((category) => category.id),
      <String>['i1'],
    );
  });

  test('cambiar de tipo descarta la categoría del otro tipo', () async {
    final harness = TransactionFormHarness();
    await _loadWithData(harness);
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    expect(viewModel.type, CategoryType.expense);
    viewModel.setCategory('e1');
    expect(viewModel.categoryId, 'e1');

    viewModel.setType(CategoryType.income);
    expect(viewModel.type, CategoryType.income);
    expect(viewModel.categoryId, isNull);

    viewModel.setCategory('e1');
    expect(viewModel.categoryId, isNull);

    viewModel.setCategory('i1');
    expect(viewModel.categoryId, 'i1');
    viewModel.setType(CategoryType.expense);
    expect(viewModel.categoryId, isNull);
  });

  test('monto inválido no guarda y muestra el mensaje único exacto', () async {
    final harness = TransactionFormHarness();
    await _loadWithData(harness);
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.setCategory('e1');
    viewModel.setAccount('a1');

    for (final invalid in <String>['', 'abc', '0', '1.500', '10,123', '-5']) {
      viewModel.setAmount(invalid);
      expect(await viewModel.save(), isFalse, reason: invalid);
      expect(
        viewModel.errorMessage,
        'Ingresá un monto mayor que cero con hasta dos decimales.',
        reason: invalid,
      );
    }
    expect(harness.movements.registerCalls, isEmpty);
  });

  test('exige categoría del tipo elegido y cuenta antes de guardar', () async {
    final harness = TransactionFormHarness();
    await _loadWithData(harness);
    final viewModel = harness.buildViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.setAmount('100,50');

    expect(await viewModel.save(), isFalse);
    expect(
      viewModel.errorMessage,
      'Seleccioná una categoría del tipo de transacción elegido.',
    );

    viewModel.setCategory('e1');
    expect(await viewModel.save(), isFalse);
    expect(viewModel.errorMessage, 'Seleccioná una cuenta.');

    viewModel.setAccount('a1');
    expect(await viewModel.save(), isTrue);
    expect(harness.movements.registerCalls, hasLength(1));
    expect(harness.movements.registerCalls.single['accountId'], 'a1');
  });
}
