import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/use_cases/register_remote_movement_use_case.dart';
import 'package:agg/features/movements/domain/use_cases/update_remote_movement_use_case.dart';
import 'package:agg/features/transactions/domain/failures/transaction_form_load_exception.dart';
import 'package:agg/features/transactions/domain/use_cases/create_transaction_account_use_case.dart';
import 'package:agg/features/transactions/domain/use_cases/create_transaction_category_use_case.dart';
import 'package:agg/features/transactions/domain/use_cases/load_transaction_form_use_case.dart';
import 'package:agg/features/transactions/domain/use_cases/save_transaction_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/transaction_doubles.dart';

LoadTransactionFormUseCase _loadUseCase(
  FakeTransactionCategoryRepository categories,
  FakeTransactionAccountRepository accounts,
  FakeTransactionMovementRepository movements,
) =>
    LoadTransactionFormUseCase(
      categories: categories,
      accounts: accounts,
      movements: movements,
    );

void main() {
  test('carga categorías, cuentas y uso por categoría del servicio remoto',
      () async {
    final categories = FakeTransactionCategoryRepository()
      ..categories.addAll(<Category>[
        transactionCategory(id: 'c1', name: 'Comida'),
        transactionCategory(id: 'c2', name: 'Viajes'),
      ]);
    final accounts = FakeTransactionAccountRepository()
      ..accounts.add(transactionAccount(id: 'a1', name: 'Efectivo'));
    final movements = FakeTransactionMovementRepository()
      ..movements.addAll(<RegisteredMovement>[
        transactionMovement(
          id: 'm1',
          categoryId: 'c1',
          type: CategoryType.expense,
          cents: 100,
        ),
        transactionMovement(
          id: 'm2',
          categoryId: 'c1',
          type: CategoryType.expense,
          cents: 200,
        ),
        transactionMovement(
          id: 'm3',
          categoryId: 'c2',
          type: CategoryType.expense,
          cents: 300,
        ),
      ]);

    final result = await _loadUseCase(categories, accounts, movements)();

    expect(result.categories, categories.categories);
    expect(result.accounts, accounts.accounts);
    expect(result.usageByCategoryId, <String, int>{'c1': 2, 'c2': 1});
    expect(result.existingMovement, isNull);
    expect(categories.getAllCalls, 1);
    expect(accounts.getAllCalls, 1);
    expect(movements.getAllCalls, 1);
  });

  test('carga el movimiento en edición por id y falla si ya no existe',
      () async {
    final movement = transactionMovement(
      id: 'm9',
      categoryId: 'c1',
      type: CategoryType.income,
      cents: 250075,
      description: 'Aguinaldo',
      date: DateTime(2026, 4, 17),
    );
    final movements = FakeTransactionMovementRepository()
      ..movements.add(movement);

    final result = await _loadUseCase(
      FakeTransactionCategoryRepository(),
      FakeTransactionAccountRepository(),
      movements,
    )(movementId: 'm9');
    expect(result.existingMovement, movement);

    await expectLater(
      _loadUseCase(
        FakeTransactionCategoryRepository(),
        FakeTransactionAccountRepository(),
        movements,
      )(movementId: 'm-desconocido'),
      throwsA(
        isA<TransactionFormLoadException>().having(
          (error) => error.message,
          'message',
          'La transacción ya no existe.',
        ),
      ),
    );
  });

  test('propaga los fallos remotos de carga sin simular éxito', () async {
    final categories = FakeTransactionCategoryRepository()
      ..getAllFailures.add(
        const RemoteFailure(RemoteFailure.unreachableMessage),
      );
    await expectLater(
      _loadUseCase(
        categories,
        FakeTransactionAccountRepository(),
        FakeTransactionMovementRepository(),
      )(),
      throwsA(isA<RemoteFailure>()),
    );
  });

  test('guardar usa el caso de uso remoto, edita si hay id y normaliza',
      () async {
    final repository = FakeTransactionMovementRepository();
    final save = SaveTransactionUseCase(
      register: RegisterRemoteMovementUseCase(repository),
      update: UpdateRemoteMovementUseCase(repository),
    );

    await save(
      amount: '123,45',
      accountId: 'a1',
      categoryId: 'c1',
      type: CategoryType.expense,
      description: '  Almuerzo  ',
      date: DateTime(2026, 5, 20, 14, 30),
    );
    expect(repository.registerCalls.single['amount'].toString(), '123.45');
    expect(repository.registerCalls.single['description'], 'Almuerzo');
    expect(repository.registerCalls.single['date'], DateTime(2026, 5, 20));

    await save(
      id: 'm1',
      amount: '10',
      accountId: 'a1',
      categoryId: 'c1',
      type: CategoryType.expense,
      description: '   ',
      date: DateTime(2026, 5, 21),
    );
    expect(repository.updateCalls.single['id'], 'm1');
    expect(repository.updateCalls.single['description'], isNull);
  });

  test('crear categoría y cuenta delega en los repositorios remotos', () async {
    final categories = FakeTransactionCategoryRepository();
    final accounts = FakeTransactionAccountRepository();

    final category = await CreateTransactionCategoryUseCase(categories)(
      name: 'Mascotas',
      type: CategoryType.expense,
      iconKey: CategoryIcon.pets,
      colour: 0xFF008C5A,
    );
    expect(categories.createCalls.single['name'], 'Mascotas');
    expect(categories.createCalls.single['type'], CategoryType.expense);
    expect(categories.createCalls.single['iconKey'], CategoryIcon.pets);
    expect(categories.createCalls.single['colour'], 0xFF008C5A);
    expect(category.isDefault, isFalse);

    final account = await CreateTransactionAccountUseCase(accounts)(
      name: 'Caja de ahorro',
    );
    expect(accounts.createNames, <String>['Caja de ahorro']);
    expect(account.name, 'Caja de ahorro');
  });
}
