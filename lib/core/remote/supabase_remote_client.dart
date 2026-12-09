import 'package:supabase_flutter/supabase_flutter.dart';

import 'remote_client.dart';
import 'remote_failure.dart';

/// Implementación de [RemoteClient] sobre el SDK oficial de Supabase (T3, S4).
///
/// Es el único lugar de los datos de negocio que conoce el SDK: traduce sus
/// excepciones a [RemoteFailure] con el texto para el usuario y si la operación
/// se puede reintentar, y entrega mapas de fila. Ningún tipo del SDK cruza hacia
/// los repositorios, los ViewModels ni las vistas.
class SupabaseRemoteClient implements RemoteClient {
  SupabaseRemoteClient(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
    RemoteSort? sort,
  }) async {
    try {
      final query = _client.from(table).select();
      final rows = sort == null
          ? await query
          : await query.order(sort.column, ascending: sort.ascending);
      return rows
          .map((row) => Map<String, Object?>.from(row))
          .toList(growable: false);
    } on PostgrestException {
      throw const RemoteFailure(
        RemoteFailure.rejectedMessage,
        canRetry: false,
      );
    } catch (_) {
      // Sin conexión, tiempo de espera agotado o respuesta ilegible: repetir la
      // misma operación puede funcionar.
      throw const RemoteFailure(RemoteFailure.unreachableMessage);
    }
  }

  @override
  Future<Map<String, Object?>> insert(
    String table,
    Map<String, Object?> values,
  ) async {
    try {
      final row = await _client.from(table).insert(values).select().single();
      return Map<String, Object?>.from(row);
    } on PostgrestException {
      throw const RemoteFailure(
        RemoteFailure.rejectedMessage,
        canRetry: false,
      );
    } catch (_) {
      throw const RemoteFailure(RemoteFailure.unreachableMessage);
    }
  }
}
