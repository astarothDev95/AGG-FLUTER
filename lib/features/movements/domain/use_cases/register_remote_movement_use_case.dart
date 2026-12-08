import '../entities/registered_movement.dart';
import '../failures/invalid_movement_exception.dart';
import '../repositories/remote_movement_repository.dart';
import '../values/movement_amount_rules.dart';

/// Registra un movimiento en el servicio remoto aplicando las reglas del dominio.
class RegisterRemoteMovementUseCase {
  RegisterRemoteMovementUseCase(this._repository);

  final RemoteMovementRepository _repository;

  /// [amount] es el texto tal como lo escribió el usuario: las reglas de forma y
  /// de rango son las mismas del flujo local ([MovementAmountRules]).
  Future<RegisteredMovement> call({
    required String amount,
    required String accountId,
    required String categoryId,
    DateTime? date,
  }) async {
    final parsedAmount = MovementAmountRules.parse(amount);
    final normalizedAccountId = accountId.trim();
    if (normalizedAccountId.isEmpty) {
      throw const InvalidMovementException('La cuenta es obligatoria.');
    }
    final normalizedCategoryId = categoryId.trim();
    if (normalizedCategoryId.isEmpty) {
      throw const InvalidMovementException('La categoría es obligatoria.');
    }

    return _repository.register(
      accountId: normalizedAccountId,
      categoryId: normalizedCategoryId,
      amount: parsedAmount,
      date: date ?? DateTime.now(),
    );
  }
}
