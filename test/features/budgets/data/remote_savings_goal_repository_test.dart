import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/features/budgets/data/repositories/remote_savings_goal_repository.dart';
import 'package:agg/features/budgets/domain/entities/savings_goal.dart';
import 'package:agg/features/budgets/domain/repositories/savings_goal_repository.dart';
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
  Future<void> deleteById(String table, String id) =>
      throw UnimplementedError('El repositorio de meta de ahorro no elimina.');
}

void main() {
  test('getLatest devuelve null cuando todavía no hay meta', () async {
    final client = _FakeRemoteClient();
    final SavingsGoalRepository repository =
        RemoteSavingsGoalRepository(client);

    final goal = await repository.getLatest();

    expect(goal, isNull);
    expect(client.selectedTables, <String>['savings_goals']);
    expect(
      client.lastSort,
      const RemoteSort('created_at', ascending: false),
    );
  });

  test('getLatest devuelve la fila creada más recientemente con Money exacto',
      () async {
    final client = _FakeRemoteClient(
      rows: <Map<String, Object?>>[
        <String, Object?>{
          'id': 'g-old',
          'user_id': 'u1',
          'name': 'Viaje',
          'target_amount': '100000.00',
          'created_at': '2024-03-01T10:00:00+00:00',
        },
        <String, Object?>{
          'id': 'g-new',
          'user_id': 'u1',
          'name': 'Auto',
          'target_amount': 250000.5,
          'created_at': '2024-03-15T10:00:00+00:00',
        },
        <String, Object?>{
          'id': 'g-mid',
          'user_id': 'u1',
          'name': 'Notebook',
          'target_amount': '150000.00',
          'created_at': '2024-03-10T10:00:00+00:00',
        },
      ],
    );
    final SavingsGoalRepository repository =
        RemoteSavingsGoalRepository(client);

    final goal = await repository.getLatest();

    expect(
      goal,
      SavingsGoal(
        name: 'Auto',
        target: const Money.fromCents(25000050),
        createdAt: DateTime.parse('2024-03-15T10:00:00+00:00'),
      ),
    );
  });

  test('upsert inserta la meta cuando no existe, sin enviar user_id', () async {
    final client = _FakeRemoteClient(
      insertedRow: <String, Object?>{
        'id': 'g-new',
        'user_id': 'u1',
        'name': 'Auto',
        'target_amount': '250000.50',
        'created_at': '2024-03-15T12:00:00+00:00',
      },
    );
    final SavingsGoalRepository repository =
        RemoteSavingsGoalRepository(client);

    final goal = await repository.upsert(
      name: 'Auto',
      target: const Money.fromCents(25000050),
    );

    expect(client.insertedTables, <String>['savings_goals']);
    expect(client.lastValues, <String, Object?>{
      'name': 'Auto',
      'target_amount': '250000.50',
    });
    expect(client.lastValues!.containsKey('user_id'), isFalse);
    expect(client.updatedTables, isEmpty);
    expect(
      goal,
      SavingsGoal(
        name: 'Auto',
        target: const Money.fromCents(25000050),
        createdAt: DateTime.parse('2024-03-15T12:00:00+00:00'),
      ),
    );
  });

  test('upsert actualiza la fila más reciente cuando ya existe', () async {
    final client = _FakeRemoteClient(
      rows: <Map<String, Object?>>[
        <String, Object?>{
          'id': 'g-old',
          'user_id': 'u1',
          'name': 'Viaje',
          'target_amount': '100000.00',
          'created_at': '2024-03-01T10:00:00+00:00',
        },
        <String, Object?>{
          'id': 'g-new',
          'user_id': 'u1',
          'name': 'Auto',
          'target_amount': '250000.50',
          'created_at': '2024-03-15T10:00:00+00:00',
        },
      ],
      updatedRow: <String, Object?>{
        'id': 'g-new',
        'user_id': 'u1',
        'name': 'Casa',
        'target_amount': '300000.00',
        'created_at': '2024-03-15T10:00:00+00:00',
      },
    );
    final SavingsGoalRepository repository =
        RemoteSavingsGoalRepository(client);

    final goal = await repository.upsert(
      name: 'Casa',
      target: const Money.fromCents(30000000),
    );

    expect(client.updatedTables, <String>['savings_goals']);
    expect(client.updatedIds, <String>['g-new']);
    expect(client.lastUpdateValues, <String, Object?>{
      'name': 'Casa',
      'target_amount': '300000.00',
    });
    expect(client.lastUpdateValues!.containsKey('user_id'), isFalse);
    expect(client.insertedTables, isEmpty);
    expect(
      goal,
      SavingsGoal(
        name: 'Casa',
        target: const Money.fromCents(30000000),
        createdAt: DateTime.parse('2024-03-15T10:00:00+00:00'),
      ),
    );
  });
}
