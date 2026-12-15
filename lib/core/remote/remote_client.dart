/// Acceso a las tablas remotas del usuario autenticado.
///
/// Es la única puerta a la red (S4): los repositorios de cada funcionalidad
/// dependen de este contrato y nunca del SDK, así que ninguna vista ni ningún
/// ViewModel ve Supabase. La implementación concreta sobre el SDK —el
/// `ApiService` equivalente de S4— llega en T3.
///
/// El dueño de cada fila y la sesión los resuelve el servicio, no el cliente:
/// ninguna operación recibe ni envía `user_id`, y la Row Level Security del
/// esquema filtra por `auth.uid()`.
///
/// Las filas se intercambian como mapas de columna a valor JSON, para que este
/// contrato no dependa de ningún paquete remoto.
///
/// Los fallos del servicio se informan lanzando una `RemoteFailure` con el
/// mensaje para el usuario y si la operación es reintentable.
abstract interface class RemoteClient {
  /// Devuelve todas las filas de [table] que la sesión actual puede leer.
  ///
  /// [filters] agrega igualdades de columna que el servicio aplica antes de
  /// devolver las filas. [sort] fija el orden que se le pide al servicio.
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
    Map<String, Object> filters = const <String, Object>{},
    RemoteSort? sort,
  });

  /// Inserta [values] en [table] y devuelve la fila guardada por el servicio.
  Future<Map<String, Object?>> insert(
    String table,
    Map<String, Object?> values,
  );

  /// Actualiza la fila de [table] cuyo `id` es [id] con [values] y devuelve la
  /// fila guardada por el servicio.
  Future<Map<String, Object?>> updateById(
    String table,
    String id,
    Map<String, Object?> values,
  );

  /// Elimina la fila de [table] cuyo `id` es [id].
  Future<void> deleteById(String table, String id);
}

/// Orden pedido al servicio remoto para una consulta.
class RemoteSort {
  const RemoteSort(this.column, {this.ascending = true});

  /// Columna por la que se ordena.
  final String column;

  /// `true` para ascendente; `false` para descendente.
  final bool ascending;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RemoteSort &&
          other.column == column &&
          other.ascending == ascending;

  @override
  int get hashCode => Object.hash(column, ascending);

  @override
  String toString() => 'RemoteSort($column, ascending: $ascending)';
}
