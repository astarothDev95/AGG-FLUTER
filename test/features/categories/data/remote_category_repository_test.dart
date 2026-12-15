import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/data/repositories/remote_category_repository.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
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
  Map<String, Object>? lastFilters;
  RemoteSort? lastSort;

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
  ) =>
      throw UnimplementedError('El repositorio de categorías no actualiza.');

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
  test('consulta la tabla de categorías y devuelve las entidades mapeadas',
      () async {
    final client = _FakeRemoteClient(<Map<String, Object?>>[
      <String, Object?>{
        'id': 'c1',
        'user_id': 'u1',
        'name': 'Comida',
        'type': 'expense',
        'icon_key': 'FOOD',
        'colour': 4294288931,
        'is_default': true,
        'created_at': '2024-03-15T10:00:00Z',
      },
      <String, Object?>{
        'id': 'c2',
        'user_id': 'u1',
        'name': 'Transporte',
        'type': 'income',
        'icon_key': 'TRANSPORT',
        'colour': 4282557941,
        'is_default': false,
        'created_at': '2024-03-16T09:30:00Z',
      },
    ]);
    final CategoryRepository repository = RemoteCategoryRepository(client);

    final categories = await repository.getAll();

    expect(categories, <Category>[
      const Category(
        id: 'c1',
        name: 'Comida',
        type: CategoryType.expense,
        iconKey: CategoryIcon.food,
        colour: 4294288931,
        isDefault: true,
      ),
      const Category(
        id: 'c2',
        name: 'Transporte',
        type: CategoryType.income,
        iconKey: CategoryIcon.transport,
        colour: 4282557941,
        isDefault: false,
      ),
    ]);
    expect(client.selectedTables, <String>['categories']);
    expect(client.lastSort, const RemoteSort('name'));
  });

  test('una clave de ícono desconocida cae en OTHER', () async {
    final client = _FakeRemoteClient(<Map<String, Object?>>[
      <String, Object?>{
        'id': 'c1',
        'name': 'Comida',
        'type': 'expense',
        'icon_key': 'DESCONOCIDO',
        'colour': 4287669422,
        'is_default': false,
      },
    ]);
    final CategoryRepository repository = RemoteCategoryRepository(client);

    final categories = await repository.getAll();

    expect(categories.single.iconKey, CategoryIcon.other);
  });

  test('crea la categoría sin enviar user_id ni is_default', () async {
    final client = _FakeRemoteClient(
      <Map<String, Object?>>[],
      insertedRow: <String, Object?>{
        'id': 'c3',
        'user_id': 'u1',
        'name': 'Mascotas',
        'type': 'expense',
        'icon_key': 'PETS',
        'colour': 4293874512,
        'is_default': false,
        'created_at': '2024-03-17T10:00:00Z',
      },
    );
    final CategoryRepository repository = RemoteCategoryRepository(client);

    final created = await repository.create(
      name: 'Mascotas',
      type: CategoryType.expense,
      iconKey: CategoryIcon.pets,
      colour: 4293874512,
    );

    expect(client.insertedTables, <String>['categories']);
    expect(client.lastValues, <String, Object?>{
      'name': 'Mascotas',
      'type': 'expense',
      'icon_key': 'PETS',
      'colour': 4293874512,
    });
    expect(client.lastValues!.containsKey('user_id'), isFalse);
    expect(client.lastValues!.containsKey('is_default'), isFalse);
    expect(
      created,
      const Category(
        id: 'c3',
        name: 'Mascotas',
        type: CategoryType.expense,
        iconKey: CategoryIcon.pets,
        colour: 4293874512,
        isDefault: false,
      ),
    );
  });

  test('elimina la categoría por id', () async {
    final client = _FakeRemoteClient(<Map<String, Object?>>[]);
    final CategoryRepository repository = RemoteCategoryRepository(client);

    await repository.delete('c3');

    expect(client.deletedTables, <String>['categories']);
    expect(client.deletedIds, <String>['c3']);
  });

  test('propaga como fallo tipado el rechazo al eliminar una predefinida',
      () async {
    final client = _FakeRemoteClient(
      <Map<String, Object?>>[],
      deleteFailure: const RemotePermissionFailure(),
    );
    final CategoryRepository repository = RemoteCategoryRepository(client);

    await expectLater(
      repository.delete('c1'),
      throwsA(
        isA<RemotePermissionFailure>()
            .having(
              (failure) => failure.canRetry,
              'canRetry',
              isFalse,
            )
            .having(
              (failure) => failure.message,
              'message',
              RemoteFailure.rejectedMessage,
            ),
      ),
    );
  });

  test('propaga como fallo tipado de fila en uso al eliminar', () async {
    final client = _FakeRemoteClient(
      <Map<String, Object?>>[],
      deleteFailure: const RemoteInUseFailure(),
    );
    final CategoryRepository repository = RemoteCategoryRepository(client);

    await expectLater(
      repository.delete('c3'),
      throwsA(
        isA<RemoteInUseFailure>().having(
          (failure) => failure.message,
          'message',
          RemoteFailure.inUseMessage,
        ),
      ),
    );
  });
}
