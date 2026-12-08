import 'package:agg/core/remote/remote_client.dart';

import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';

/// Implementación remota de [AccountRepository].
class RemoteAccountRepository implements AccountRepository {
  RemoteAccountRepository(this._client);

  /// Tabla del esquema (`supabase/schema.sql`) que respalda la entidad maestra.
  static const String _table = 'accounts';

  final RemoteClient _client;

  @override
  Future<List<Account>> getAll() async {
    final rows = await _client.selectAll(
      _table,
      sort: const RemoteSort('name'),
    );
    return rows.map(_toAccount).toList(growable: false);
  }

  /// Mapea una fila del servicio a la entidad; las columnas que la entidad no
  /// usa (`user_id`, `created_at`) se descartan acá.
  static Account _toAccount(Map<String, Object?> row) => Account(
        id: row['id']! as String,
        name: row['name']! as String,
      );
}
