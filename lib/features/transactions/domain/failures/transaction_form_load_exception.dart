/// Fallo de carga del formulario con un mensaje para el usuario (S7, S16).
class TransactionFormLoadException implements Exception {
  const TransactionFormLoadException(this.message);

  final String message;

  @override
  String toString() => message;
}
