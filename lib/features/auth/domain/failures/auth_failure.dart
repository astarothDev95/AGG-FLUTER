/// Fallo del servicio de autenticación (S2).
///
/// [message] es el texto para el usuario, ya en español; [canRetry] dice si
/// repetir la misma operación puede funcionar (fallo de red o del servicio).
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.canRetry = false});

  /// Texto que la interfaz muestra al usuario.
  final String message;

  /// `true` si reintentar la misma operación puede funcionar.
  final bool canRetry;

  @override
  String toString() => message;
}
