import 'package:agg/core/remote/remote_client.dart';

import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

/// Implementación remota de [CategoryRepository].
class RemoteCategoryRepository implements CategoryRepository {
  RemoteCategoryRepository(this._client);

  /// Tabla del esquema (`supabase/schema.sql`) que respalda la entidad maestra.
  static const String _table = 'categories';

  final RemoteClient _client;

  @override
  Future<List<Category>> getAll() async {
    final rows = await _client.selectAll(
      _table,
      sort: const RemoteSort('name'),
    );
    return rows.map(_toCategory).toList(growable: false);
  }

  @override
  Future<Category> create({
    required String name,
    required CategoryType type,
    required CategoryIcon iconKey,
    required int colour,
  }) async {
    // `user_id` lo completa el servicio con `auth.uid()` y `is_default` queda en
    // su valor por defecto (`false`): una categoría nueva es siempre del usuario.
    final row = await _client.insert(_table, <String, Object?>{
      'name': name,
      'type': type.wireValue,
      'icon_key': iconKey.wireValue,
      'colour': colour,
    });
    return _toCategory(row);
  }

  @override
  Future<void> delete(String id) => _client.deleteById(_table, id);

  /// Mapea una fila del servicio a la entidad; las columnas que la entidad no
  /// usa (`user_id`, `created_at`) se descartan acá.
  static Category _toCategory(Map<String, Object?> row) => Category(
        id: row['id']! as String,
        name: row['name']! as String,
        type: CategoryType.fromWire(row['type']),
        iconKey: CategoryIcon.fromWire(row['icon_key']),
        colour: (row['colour']! as num).toInt(),
        isDefault: row['is_default']! as bool,
      );
}
