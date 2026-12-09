/// Las credenciales ingresadas no cumplen las reglas del dominio (S5).
class InvalidAuthInputException implements Exception {
  const InvalidAuthInputException(this.message);

  /// Texto para el usuario.
  final String message;

  @override
  String toString() => message;
}
