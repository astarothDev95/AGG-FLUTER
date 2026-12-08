import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/features/categories/data/repositories/remote_category_repository.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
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
      throw UnimplementedError('El repositorio de categorías no inserta.');
}

void main() {
  test('consulta la tabla de categorías y devuelve las entidades mapeadas',
      () async {
    final client = _FakeRemoteClient(<Map<String, Object?>>[
      <String, Object?>{
        'id': 'c1',
        'user_id': 'u1',
        'name': 'Comida',
        'created_at': '2024-03-15T10:00:00Z',
      },
      <String, Object?>{
        'id': 'c2',
        'user_id': 'u1',
        'name': 'Transporte',
        'created_at': '2024-03-16T09:30:00Z',
      },
    ]);
    final CategoryRepository repository = RemoteCategoryRepository(client);

    final categories = await repository.getAll();

    expect(categories, <Category>[
      const Category(id: 'c1', name: 'Comida'),
      const Category(id: 'c2', name: 'Transporte'),
    ]);
    expect(client.selectedTables, <String>['categories']);
    expect(client.lastSort, const RemoteSort('name'));
  });
}
