import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/features/movements/data/repositories/remote_movement_repository.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble escrito a mano del cliente remoto: sin red y sin paquetes de mocking.
class _FakeRemoteClient implements RemoteClient {
  _FakeRemoteClient({
    this.rows = const <Map<String, Object?>>[],
    this.insertedRow = const <String, Object?>{},
  });

  final List<Map<String, Object?>> rows;
  final Map<String, Object?> insertedRow;
  final List<String> selectedTables = <String>[];
  final List<String> insertedTables = <String>[];
  RemoteSort? lastSort;
  Map<String, Object?>? lastValues;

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
  ) =>
      throw UnimplementedError(
        'El doble de movimientos no actualiza en esta prueba.',
      );

  @override
  Future<void> deleteById(String table, String id) =>
      throw UnimplementedError(
        'El doble de movimientos no elimina en esta prueba.',
      );
}

void main() {
  test('registra el movimiento con la cuenta y la categoría indicadas',
      () async {
    final client = _FakeRemoteClient(
      insertedRow: <String, Object?>{
        'id': 'm1',
        'user_id': 'u1',
        'account_id': 'a1',
        'category_id': 'c1',
        'amount': 1234.5,
        'occurred_at': '2024-03-15T12:30:00+00:00',
        'created_at': '2024-03-15T12:31:00+00:00',
      },
    );
    final RemoteMovementRepository repository = RemoteClientMovementRepository(
      client,
    );

    final movement = await repository.register(
      accountId: 'a1',
      categoryId: 'c1',
      amount: 1234.5,
      date: DateTime.utc(2024, 3, 15, 12, 30),
    );

    expect(client.insertedTables, <String>['movements']);
    // El dueño de la fila lo resuelve el servicio (`user_id` tiene
    // `default auth.uid()`), por eso la fila enviada no lo incluye.
    expect(client.lastValues, <String, Object?>{
      'account_id': 'a1',
      'category_id': 'c1',
      'amount': '1234.50',
      'occurred_at': '2024-03-15T12:30:00.000Z',
    });
    expect(
      movement,
      RegisteredMovement(
        id: 'm1',
        accountId: 'a1',
        categoryId: 'c1',
        amount: 1234.5,
        date: DateTime.parse('2024-03-15T12:30:00+00:00').toLocal(),
      ),
    );
  });

  test('consulta la tabla de movimientos y los devuelve mapeados', () async {
    final client = _FakeRemoteClient(
      rows: <Map<String, Object?>>[
        <String, Object?>{
          'id': 'm2',
          'user_id': 'u1',
          'account_id': 'a2',
          'category_id': 'c1',
          'amount': 1500,
          'occurred_at': '2024-03-16T09:00:00+00:00',
          'created_at': '2024-03-16T09:00:01+00:00',
        },
        <String, Object?>{
          'id': 'm1',
          'user_id': 'u1',
          'account_id': 'a1',
          'category_id': 'c2',
          'amount': 1234.5,
          'occurred_at': '2024-03-15T12:30:00+00:00',
          'created_at': '2024-03-15T12:31:00+00:00',
        },
      ],
    );
    final RemoteMovementRepository repository = RemoteClientMovementRepository(
      client,
    );

    final movements = await repository.getAll();

    expect(movements, <RegisteredMovement>[
      RegisteredMovement(
        id: 'm2',
        accountId: 'a2',
        categoryId: 'c1',
        amount: 1500,
        date: DateTime.parse('2024-03-16T09:00:00+00:00').toLocal(),
      ),
      RegisteredMovement(
        id: 'm1',
        accountId: 'a1',
        categoryId: 'c2',
        amount: 1234.5,
        date: DateTime.parse('2024-03-15T12:30:00+00:00').toLocal(),
      ),
    ]);
    expect(client.selectedTables, <String>['movements']);
    expect(
      client.lastSort,
      const RemoteSort('occurred_at', ascending: false),
    );
  });
}
