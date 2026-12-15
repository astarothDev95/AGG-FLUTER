import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/features/budgets/data/repositories/remote_budget_repository.dart';
import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/budgets/domain/repositories/budget_repository.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble escrito a mano del cliente remoto: sin red y sin paquetes de mocking.
class _FakeRemoteClient implements RemoteClient {
  _FakeRemoteClient({
    this.rows = const <Map<String, Object?>>[],
    this.insertedRow = const <String, Object?>{},
    this.updatedRow = const <String, Object?>{},
  });

  final List<Map<String, Object?>> rows;
  final Map<String, Object?> insertedRow;
  final Map<String, Object?> updatedRow;
  final List<String> selectedTables = <String>[];
  final List<String> insertedTables = <String>[];
  final List<String> updatedTables = <String>[];
  final List<String> updatedIds = <String>[];
  Map<String, Object?>? lastValues;
  Map<String, Object?>? lastUpdateValues;

  @override
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
    Map<String, Object> filters = const <String, Object>{},
    RemoteSort? sort,
  }) async {
    selectedTables.add(table);
    return rows;
  }

  @override
  Future<Map<String, Object?>> insert(
    String table,
    Map<String, Object?> values,
  ) async {
    insertedTables.add(table);
    lastValues = values;
    return insertedRow;
  }

  @override
  Future<Map<String, Object?>> updateById(
    String table,
    String id,
    Map<String, Object?> values,
  ) async {
    updatedTables.add(table);
    updatedIds.add(id);
    lastUpdateValues = values;
    return updatedRow;
  }

  @override
  Future<void> deleteById(String table, String id) =>
      throw UnimplementedError('El repositorio de presupuestos no elimina.');
}

void main() {
  test('lista el presupuesto general y los de categoría con Money exacto',
      () async {
    final client = _FakeRemoteClient(
      rows: <Map<String, Object?>>[
        <String, Object?>{
          'id': 'b-general',
          'user_id': 'u1',
          'category_id': null,
          'limit_amount': '500000.00',
        },
        <String, Object?>{
          'id': 'b-food',
          'user_id': 'u1',
          'category_id': 'c1',
          'limit_amount': 25000.5,
        },
      ],
    );
    final BudgetRepository repository = RemoteBudgetRepository(client);

    final budgets = await repository.getAll();

    expect(budgets, <Budget>[
      Budget(
        id: 'b-general',
        limit: const Money.fromCents(50000000),
      ),
      Budget(
        id: 'b-food',
        categoryId: 'c1',
        limit: const Money.fromCents(2500050),
      ),
    ]);
    expect(client.selectedTables, <String>['budgets']);
  });

  test('inserta el presupuesto general cuando no existe', () async {
    final client = _FakeRemoteClient(
      insertedRow: <String, Object?>{
        'id': 'b-new',
        'user_id': 'u1',
        'category_id': null,
        'limit_amount': 500000,
      },
    );
    final BudgetRepository repository = RemoteBudgetRepository(client);

    final budget = await repository.upsert(
      limit: const Money.fromCents(50000000),
    );

    expect(client.selectedTables, <String>['budgets']);
    expect(client.insertedTables, <String>['budgets']);
    expect(client.lastValues, <String, Object?>{
      'category_id': null,
      'limit_amount': '500000.00',
    });
    expect(client.lastValues!.containsKey('user_id'), isFalse);
    expect(client.updatedTables, isEmpty);
    expect(
      budget,
      Budget(id: 'b-new', limit: const Money.fromCents(50000000)),
    );
  });

  test('actualiza el presupuesto general existente sin insertar duplicados',
      () async {
    final client = _FakeRemoteClient(
      rows: <Map<String, Object?>>[
        <String, Object?>{
          'id': 'b-general',
          'category_id': null,
          'limit_amount': '500000.00',
        },
        <String, Object?>{
          'id': 'b-food',
          'category_id': 'c1',
          'limit_amount': '100.00',
        },
      ],
      updatedRow: <String, Object?>{
        'id': 'b-general',
        'category_id': null,
        'limit_amount': '750000.00',
      },
    );
    final BudgetRepository repository = RemoteBudgetRepository(client);

    final budget = await repository.upsert(
      limit: const Money.fromCents(75000000),
    );

    expect(client.updatedTables, <String>['budgets']);
    expect(client.updatedIds, <String>['b-general']);
    expect(client.lastUpdateValues, <String, Object?>{
      'limit_amount': '750000.00',
    });
    expect(client.insertedTables, isEmpty);
    expect(
      budget,
      Budget(id: 'b-general', limit: const Money.fromCents(75000000)),
    );
  });

  test('inserta el presupuesto de una categoría de egreso cuando no existe',
      () async {
    final client = _FakeRemoteClient(
      rows: <Map<String, Object?>>[
        <String, Object?>{
          'id': 'b-general',
          'category_id': null,
          'limit_amount': '500000.00',
        },
      ],
      insertedRow: <String, Object?>{
        'id': 'b-food',
        'category_id': 'c1',
        'limit_amount': '1234.50',
      },
    );
    final BudgetRepository repository = RemoteBudgetRepository(client);

    final budget = await repository.upsert(
      categoryId: 'c1',
      limit: const Money.fromCents(123450),
    );

    expect(client.insertedTables, <String>['budgets']);
    expect(client.lastValues, <String, Object?>{
      'category_id': 'c1',
      'limit_amount': '1234.50',
    });
    expect(client.lastValues!.containsKey('user_id'), isFalse);
    expect(client.updatedTables, isEmpty);
    expect(
      budget,
      Budget(
        id: 'b-food',
        categoryId: 'c1',
        limit: const Money.fromCents(123450),
      ),
    );
  });

  test('actualiza sólo el presupuesto de la misma categoría sin duplicarlo',
      () async {
    final client = _FakeRemoteClient(
      rows: <Map<String, Object?>>[
        <String, Object?>{
          'id': 'b-general',
          'category_id': null,
          'limit_amount': '500000.00',
        },
        <String, Object?>{
          'id': 'b-food',
          'category_id': 'c1',
          'limit_amount': '1234.50',
        },
        <String, Object?>{
          'id': 'b-transport',
          'category_id': 'c2',
          'limit_amount': '800.00',
        },
      ],
      updatedRow: <String, Object?>{
        'id': 'b-food',
        'category_id': 'c1',
        'limit_amount': '2000.00',
      },
    );
    final BudgetRepository repository = RemoteBudgetRepository(client);

    final budget = await repository.upsert(
      categoryId: 'c1',
      limit: const Money.fromCents(200000),
    );

    expect(client.updatedIds, <String>['b-food']);
    expect(client.lastUpdateValues, <String, Object?>{
      'limit_amount': '2000.00',
    });
    expect(client.insertedTables, isEmpty);
    expect(
      budget,
      Budget(
        id: 'b-food',
        categoryId: 'c1',
        limit: const Money.fromCents(200000),
      ),
    );
  });

  test('rechaza un importe ilegible en la fila remota', () async {
    final client = _FakeRemoteClient(
      rows: <Map<String, Object?>>[
        <String, Object?>{
          'id': 'b1',
          'category_id': null,
          'limit_amount': null,
        },
      ],
    );
    final BudgetRepository repository = RemoteBudgetRepository(client);

    await expectLater(repository.getAll(), throwsA(isA<FormatException>()));
  });
}
