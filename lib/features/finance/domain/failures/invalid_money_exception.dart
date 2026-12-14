/// El texto ingresado no representa un monto válido (S7, S15).
class InvalidMoneyException implements Exception {
  const InvalidMoneyException(this.message);

  /// Texto para el usuario.
  final String message;

  @override
  String toString() => message;
}
