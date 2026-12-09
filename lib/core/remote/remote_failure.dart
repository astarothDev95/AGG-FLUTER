/// Fallo del servicio remoto al consultar o escribir datos de negocio.
///
/// S4 exige informar al usuario de los fallos de red y ofrecerle un reintento:
/// [canRetry] dice si repetir la misma operación puede funcionar, y [message] es
/// el texto que la interfaz muestra.
class RemoteFailure implements Exception {
  const RemoteFailure(this.message, {this.canRetry = true});

  /// Texto para el usuario cuando el servicio no responde.
  static const String unreachableMessage =
      'No se pudo conectar con el servicio. Revisá tu conexión e intentá de '
      'nuevo.';

  /// Texto para el usuario cuando el servicio rechaza la operación (permisos,
  /// validación del esquema). Repetirla no cambia el resultado.
  static const String rejectedMessage =
      'El servicio rechazó la operación.';

  /// Texto que la interfaz muestra al usuario.
  final String message;

  /// `true` si reintentar la misma operación puede funcionar (fallo de red o del
  /// servicio); `false` si repetirla no cambia el resultado.
  final bool canRetry;

  @override
  String toString() => message;
}
