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

  /// Mapea una fila del servicio a la entidad; las columnas que la entidad no
  /// usa (`user_id`, `created_at`) se descartan acá.
  static Category _toCategory(Map<String, Object?> row) => Category(
        id: row['id']! as String,
        name: row['name']! as String,
      );
}
