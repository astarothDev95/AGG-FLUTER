/// Un movimiento ya guardado en el servicio remoto (entidad transaccional, S3).
///
/// Relaciona una cuenta y una categoría existentes por su identificador. El dueño
/// de la fila no viaja en la entidad: lo resuelve el servicio a partir de la
/// sesión.
class RegisteredMovement {
  const RegisteredMovement({
    required this.id,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.date,
  });

  /// Identificador que asigna el servicio remoto.
  final String id;

  /// Cuenta relacionada.
  final String accountId;

  /// Categoría relacionada.
  final String categoryId;

  /// Importe del movimiento; en el esquema se guarda como `numeric(12,2)`.
  final double amount;

  /// Fecha del movimiento en hora local.
  final DateTime date;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RegisteredMovement &&
          other.id == id &&
          other.accountId == accountId &&
          other.categoryId == categoryId &&
          other.amount == amount &&
          other.date == date;

  @override
  int get hashCode => Object.hash(id, accountId, categoryId, amount, date);

  @override
  String toString() =>
      'RegisteredMovement(id: $id, accountId: $accountId, '
      'categoryId: $categoryId, amount: $amount, date: $date)';
}
