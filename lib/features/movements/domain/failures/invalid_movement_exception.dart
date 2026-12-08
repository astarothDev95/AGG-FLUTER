/// El movimiento pedido no cumple las reglas del dominio.
class InvalidMovementException implements Exception {
  const InvalidMovementException(this.message);

  final String message;

  @override
  String toString() => message;
}
