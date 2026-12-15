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
    Map<String, Object> filters = const <String, Object>{},
    RemoteSort? sort,
  }) async {
    try {
      var query = _client.from(table).select();
      for (final entry in filters.entries) {
        query = query.eq(entry.key, entry.value);
      }
      final rows = sort == null
          ? await query
          : await query.order(sort.column, ascending: sort.ascending);
      return rows
          .map((row) => Map<String, Object?>.from(row))
          .toList(growable: false);
    } on PostgrestException catch (error) {
      throw _translate(error);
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
    } on PostgrestException catch (error) {
      throw _translate(error);
    } catch (_) {
      throw const RemoteFailure(RemoteFailure.unreachableMessage);
    }
  }

  @override
  Future<Map<String, Object?>> updateById(
    String table,
    String id,
    Map<String, Object?> values,
  ) async {
    try {
      final row = await _client
          .from(table)
          .update(values)
          .eq('id', id)
          .select()
          .single();
      return Map<String, Object?>.from(row);
    } on PostgrestException catch (error) {
      throw _translate(error);
    } catch (_) {
      throw const RemoteFailure(RemoteFailure.unreachableMessage);
    }
  }

  @override
  Future<void> deleteById(String table, String id) async {
    try {
      await _client.from(table).delete().eq('id', id);
    } on PostgrestException catch (error) {
      throw _translate(error, deleting: true);
    } catch (_) {
      throw const RemoteFailure(RemoteFailure.unreachableMessage);
    }
  }

  /// Traduce la excepción del SDK a un fallo de dominio. Una clave foránea rota
  /// al eliminar significa «fila en uso»; un rechazo de permisos o RLS no es
  /// reintentable.
  static RemoteFailure _translate(
    PostgrestException error, {
    bool deleting = false,
  }) {
    final code = error.code;
    if (deleting && code == '23503') {
      return const RemoteInUseFailure();
    }
    if (code == '42501') {
      return const RemotePermissionFailure();
    }
    return const RemoteFailure(
      RemoteFailure.rejectedMessage,
      canRetry: false,
    );
  }
}
