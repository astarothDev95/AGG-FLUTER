import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/features/accounts/data/repositories/remote_account_repository.dart';
import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/accounts/domain/repositories/account_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble escrito a mano del cliente remoto: sin red y sin paquetes de mocking.
class _FakeRemoteClient implements RemoteClient {
  _FakeRemoteClient(this.rows);

  final List<Map<String, Object?>> rows;
  final List<String> selectedTables = <String>[];
  RemoteSort? lastSort;

  @override
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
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
  ) =>
      throw UnimplementedError('El repositorio de cuentas no inserta.');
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
}
