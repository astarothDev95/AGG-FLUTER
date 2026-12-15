import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/data/repositories/remote_movement_repository.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';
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
  final List<String> deletedTables = <String>[];
  final List<String> deletedIds = <String>[];
  Map<String, Object>? lastFilters;
  RemoteSort? lastSort;
  Map<String, Object?>? lastValues;
  Map<String, Object?>? lastUpdateValues;

  @override
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
    Map<String, Object> filters = const <String, Object>{},
    RemoteSort? sort,
  }) async {
    selectedTables.add(table);
    lastFilters = filters;
    lastSort = sort;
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
  Future<void> deleteById(String table, String id) async {
    deletedTables.add(table);
    deletedIds.add(id);
  }
}

Map<String, Object?> _row({
  required String id,
  required String occurredAt,
  required String createdAt,
  String type = 'expense',
  String? description,
  Object? amount = 1234.5,
  String accountId = 'a1',
  String categoryId = 'c1',
}) =>
    <String, Object?>{
      'id': id,
      'user_id': 'u1',
      'account_id': accountId,
      'category_id': categoryId,
      'type': type,
      'description': description,
      'amount': amount,
      'occurred_at': occurredAt,
      'created_at': createdAt,
    };

RegisteredMovement _movement({
  required String id,
  required DateTime date,
  required CategoryType type,
  String? description,
  int cents = 123450,
  String accountId = 'a1',
  String categoryId = 'c1',
}) =>
    RegisteredMovement(
      id: id,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      description: description,
      amount: Money.fromCents(cents),
      date: date,
    );

void main() {
  test('consulta movimientos ordenados por fecha y luego por creación',
      () async {
    final client = _FakeRemoteClient(
      rows: <Map<String, Object?>>[
        _row(
          id: 'm-old-created',
          occurredAt: DateTime(2024, 3, 15, 9).toUtc().toIso8601String(),
          createdAt: '2024-03-15T09:00:01+00:00',
          type: 'income',
          description: 'Sueldo',
          amount: '1500.00',
          accountId: 'a2',
          categoryId: 'c2',
        ),
        _row(
          id: 'm-new-date',
          occurredAt: DateTime(2024, 3, 16, 8).toUtc().toIso8601String(),
          createdAt: '2024-03-16T08:00:00+00:00',
          amount: 20,
        ),
        _row(
          id: 'm-new-created',
          occurredAt: DateTime(2024, 3, 15, 9).toUtc().toIso8601String(),
          createdAt: '2024-03-15T09:05:00+00:00',
          description: 'Almuerzo',
          amount: 12.5,
        ),
      ],
    );
    final RemoteMovementRepository repository = RemoteClientMovementRepository(
      client,
    );

    final movements = await repository.getAll();

    expect(movements.map((movement) => movement.id), <String>[
      'm-new-date',
      'm-new-created',
      'm-old-created',
    ]);
    expect(movements[0], _movement(
      id: 'm-new-date',
      date: DateTime(2024, 3, 16),
      type: CategoryType.expense,
      cents: 2000,
    ));
    expect(movements[1], _movement(
      id: 'm-new-created',
      date: DateTime(2024, 3, 15),
      type: CategoryType.expense,
      description: 'Almuerzo',
      cents: 1250,
    ));
    expect(movements[2], _movement(
      id: 'm-old-created',
      date: DateTime(2024, 3, 15),
      type: CategoryType.income,
      description: 'Sueldo',
      cents: 150000,
      accountId: 'a2',
      categoryId: 'c2',
    ));
    expect(client.selectedTables, <String>['movements']);
    expect(
      client.lastSort,
      const RemoteSort('occurred_at', ascending: false),
    );
  });

  test('mapea el día calendario local aunque el instante esté cerca de medianoche',
      () {
    final rows = <Map<String, Object?>>[
      _row(
        id: 'm-after',
        occurredAt: DateTime(2024, 3, 15, 0, 5).toUtc().toIso8601String(),
        createdAt: '2024-03-15T04:00:00+00:00',
      ),
      _row(
        id: 'm-before',
        occurredAt: DateTime(2024, 3, 14, 23, 55).toUtc().toIso8601String(),
        createdAt: '2024-03-15T05:00:00+00:00',
      ),
    ];
    final client = _FakeRemoteClient(rows: rows);
    final RemoteMovementRepository repository = RemoteClientMovementRepository(
      client,
    );

    return repository.getAll().then((movements) {
      expect(movements.map((movement) => movement.date), <DateTime>[
        DateTime(2024, 3, 15),
        DateTime(2024, 3, 14),
      ]);
    });
  });

  test('registra el movimiento con tipo, descripción e importe exacto',
      () async {
    final date = DateTime(2024, 3, 15, 23, 30);
    final client = _FakeRemoteClient(
      insertedRow: _row(
        id: 'm1',
        occurredAt: DateTime(2024, 3, 15).toUtc().toIso8601String(),
        createdAt: '2024-03-15T12:31:00+00:00',
        type: 'income',
        description: 'Sueldo',
        amount: 1234.5,
        accountId: 'a1',
        categoryId: 'c1',
      ),
    );
    final RemoteMovementRepository repository = RemoteClientMovementRepository(
      client,
    );

    final movement = await repository.register(
      accountId: 'a1',
      categoryId: 'c1',
      type: CategoryType.income,
      description: 'Sueldo',
      amount: const Money.fromCents(123450),
      date: date,
    );

    expect(client.insertedTables, <String>['movements']);
    expect(client.lastValues, <String, Object?>{
      'account_id': 'a1',
      'category_id': 'c1',
      'type': 'income',
      'description': 'Sueldo',
      'amount': '1234.50',
      'occurred_at': DateTime(2024, 3, 15).toUtc().toIso8601String(),
    });
    expect(client.lastValues!.containsKey('user_id'), isFalse);
    expect(
      movement,
      _movement(
        id: 'm1',
        date: DateTime(2024, 3, 15),
        type: CategoryType.income,
        description: 'Sueldo',
      ),
    );
  });

  test('registra una descripción nula sin enviar user_id', () async {
    final client = _FakeRemoteClient(
      insertedRow: _row(
        id: 'm2',
        occurredAt: DateTime(2024, 3, 15).toUtc().toIso8601String(),
        createdAt: '2024-03-15T12:31:00+00:00',
        amount: 10,
      ),
    );
    final RemoteMovementRepository repository = RemoteClientMovementRepository(
      client,
    );

    final movement = await repository.register(
      accountId: 'a1',
      categoryId: 'c1',
      type: CategoryType.expense,
      amount: const Money.fromCents(1000),
      date: DateTime(2024, 3, 15),
    );

    expect(client.lastValues, <String, Object?>{
      'account_id': 'a1',
      'category_id': 'c1',
      'type': 'expense',
      'description': null,
      'amount': '10.00',
      'occurred_at': DateTime(2024, 3, 15).toUtc().toIso8601String(),
    });
    expect(client.lastValues!.containsKey('user_id'), isFalse);
    expect(movement.description, isNull);
  });

  test('actualiza el movimiento por id sin enviar user_id', () async {
    final client = _FakeRemoteClient(
      updatedRow: _row(
        id: 'm1',
        occurredAt: DateTime(2024, 3, 17).toUtc().toIso8601String(),
        createdAt: '2024-03-15T12:31:00+00:00',
        type: 'income',
        description: 'Aguinaldo',
        amount: 2500.75,
        accountId: 'a2',
        categoryId: 'c2',
      ),
    );
    final RemoteMovementRepository repository = RemoteClientMovementRepository(
      client,
    );

    final movement = await repository.updateById(
      id: 'm1',
      accountId: 'a2',
      categoryId: 'c2',
      type: CategoryType.income,
      description: 'Aguinaldo',
      amount: const Money.fromCents(250075),
      date: DateTime(2024, 3, 17),
    );

    expect(client.updatedTables, <String>['movements']);
    expect(client.updatedIds, <String>['m1']);
    expect(client.lastUpdateValues, <String, Object?>{
      'account_id': 'a2',
      'category_id': 'c2',
      'type': 'income',
      'description': 'Aguinaldo',
      'amount': '2500.75',
      'occurred_at': DateTime(2024, 3, 17).toUtc().toIso8601String(),
    });
    expect(client.lastUpdateValues!.containsKey('user_id'), isFalse);
    expect(client.insertedTables, isEmpty);
    expect(
      movement,
      _movement(
        id: 'm1',
        date: DateTime(2024, 3, 17),
        type: CategoryType.income,
        description: 'Aguinaldo',
        cents: 250075,
        accountId: 'a2',
        categoryId: 'c2',
      ),
    );
  });

  test('elimina el movimiento por id', () async {
    final client = _FakeRemoteClient();
    final RemoteMovementRepository repository = RemoteClientMovementRepository(
      client,
    );

    await repository.deleteById('m1');

    expect(client.deletedTables, <String>['movements']);
    expect(client.deletedIds, <String>['m1']);
  });

  test('propaga los fallos tipados del cliente al actualizar y eliminar',
      () async {
    final client = _FailingRemoteClient();
    final RemoteMovementRepository repository = RemoteClientMovementRepository(
      client,
    );

    await expectLater(
      repository.updateById(
        id: 'm1',
        accountId: 'a1',
        categoryId: 'c1',
        type: CategoryType.expense,
        amount: const Money.fromCents(100),
        date: DateTime(2024, 3, 15),
      ),
      throwsA(isA<RemotePermissionFailure>()),
    );
    await expectLater(
      repository.deleteById('m1'),
      throwsA(isA<RemoteInUseFailure>()),
    );
  });
}

class _FailingRemoteClient extends _FakeRemoteClient {
  @override
  Future<Map<String, Object?>> updateById(
    String table,
    String id,
    Map<String, Object?> values,
  ) async =>
      throw const RemotePermissionFailure();

  @override
  Future<void> deleteById(String table, String id) async =>
      throw const RemoteInUseFailure();
}
