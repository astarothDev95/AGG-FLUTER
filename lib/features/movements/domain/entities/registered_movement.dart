import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';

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
    required this.type,
    this.description,
    required this.amount,
    required this.date,
  });

  /// Identificador que asigna el servicio remoto.
  final String id;

  /// Cuenta relacionada.
  final String accountId;

  /// Categoría relacionada.
  final String categoryId;

  /// Ingreso o egreso; debe coincidir con el tipo de la categoría.
  final CategoryType type;

  /// Descripción opcional; `null` cuando no se escribió.
  final String? description;

  /// Importe exacto del movimiento; en el esquema se guarda como `numeric(12,2)`.
  final Money amount;

  /// Fecha calendario local del movimiento (solo año, mes y día).
  final DateTime date;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RegisteredMovement &&
          other.id == id &&
          other.accountId == accountId &&
          other.categoryId == categoryId &&
          other.type == type &&
          other.description == description &&
          other.amount == amount &&
          other.date == date;

  @override
  int get hashCode => Object.hash(
        id,
        accountId,
        categoryId,
        type,
        description,
        amount,
        date,
      );

  @override
  String toString() =>
      'RegisteredMovement(id: $id, accountId: $accountId, '
      'categoryId: $categoryId, type: $type, description: $description, '
      'amount: ${amount.format()}, date: $date)';
}
