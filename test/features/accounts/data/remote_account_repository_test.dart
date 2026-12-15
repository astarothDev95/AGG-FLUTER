import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/accounts/data/repositories/remote_account_repository.dart';
import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/accounts/domain/repositories/account_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble escrito a mano del cliente remoto: sin red y sin paquetes de mocking.
class _FakeRemoteClient implements RemoteClient {
  _FakeRemoteClient(
    this.rows, {
    this.insertedRow = const <String, Object?>{},
    this.deleteFailure,
  });

  final List<Map<String, Object?>> rows;
  final Map<String, Object?> insertedRow;
  final RemoteFailure? deleteFailure;
  final List<String> selectedTables = <String>[];
  final List<String> insertedTables = <String>[];
  final List<String> deletedTables = <String>[];
  final List<String> deletedIds = <String>[];
  Map<String, Object?>? lastValues;
  RemoteSort? lastSort;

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
      throw UnimplementedError('El repositorio de cuentas no actualiza.');

  @override
  Future<void> deleteById(String table, String id) async {
    deletedTables.add(table);
    deletedIds.add(id);
    final failure = deleteFailure;
    if (failure != null) {
      throw failure;
    }
  }
}

void main() {
  test('consulta la tabla de cuentas y devuelve las entidades mapeadas',
      () async {
    final client = _FakeRemoteClient(<Map<String, Object?>>[
      <String, Object?>{
        'id': 'a1',
        'user_id': 'u1',
        'name': 'Efectivo',
        'created_at': '2024-03-15T10:00:00Z',
      },
      <String, Object?>{
        'id': 'a2',
        'user_id': 'u1',
        'name': 'Caja de ahorro',
        'created_at': '2024-03-16T09:30:00Z',
      },
    ]);
    final AccountRepository repository = RemoteAccountRepository(client);

    final accounts = await repository.getAll();

    expect(accounts, <Account>[
      const Account(id: 'a1', name: 'Efectivo'),
      const Account(id: 'a2', name: 'Caja de ahorro'),
    ]);
    expect(client.selectedTables, <String>['accounts']);
    expect(client.lastSort, const RemoteSort('name'));
  });

  test('crea la cuenta sin enviar user_id', () async {
    final client = _FakeRemoteClient(
      <Map<String, Object?>>[],
      insertedRow: <String, Object?>{
        'id': 'a3',
        'user_id': 'u1',
        'name': 'Tarjeta',
        'created_at': '2024-03-17T10:00:00Z',
      },
    );
    final AccountRepository repository = RemoteAccountRepository(client);

    final created = await repository.create(name: 'Tarjeta');

    expect(client.insertedTables, <String>['accounts']);
    expect(client.lastValues, <String, Object?>{'name': 'Tarjeta'});
    expect(client.lastValues!.containsKey('user_id'), isFalse);
    expect(created, const Account(id: 'a3', name: 'Tarjeta'));
  });

  test('elimina la cuenta por id', () async {
    final client = _FakeRemoteClient(<Map<String, Object?>>[]);
    final AccountRepository repository = RemoteAccountRepository(client);

    await repository.delete('a3');

    expect(client.deletedTables, <String>['accounts']);
    expect(client.deletedIds, <String>['a3']);
  });

  test('una cuenta en uso se informa con el fallo tipado compartido',
      () async {
    final client = _FakeRemoteClient(
      <Map<String, Object?>>[],
      deleteFailure: const RemoteInUseFailure(),
    );
    final AccountRepository repository = RemoteAccountRepository(client);

    await expectLater(
      repository.delete('a1'),
      throwsA(
        isA<RemoteInUseFailure>()
            .having(
              (failure) => failure.message,
              'message',
              'No se puede eliminar: tiene transacciones registradas.',
            )
            .having((failure) => failure.canRetry, 'canRetry', isFalse),
      ),
    );
  });
}
