import '../entities/movement.dart';
import '../failures/invalid_movement_exception.dart';
import '../repositories/movement_repository.dart';

/// Registra un movimiento aplicando las reglas del dominio.
class RegisterMovementUseCase {
  RegisterMovementUseCase(this._repository);

  final MovementRepository _repository;

  Future<Movement> call({
    required double amount,
    required String account,
    required String category,
    DateTime? date,
  }) async {
    if (!amount.isFinite || amount <= 0) {
      throw const InvalidMovementException('El monto debe ser mayor a cero.');
    }
    final normalizedAccount = account.trim();
    if (normalizedAccount.isEmpty) {
      throw const InvalidMovementException('La cuenta es obligatoria.');
    }
    final normalizedCategory = category.trim();
    if (normalizedCategory.isEmpty) {
      throw const InvalidMovementException('La categoría es obligatoria.');
    }

    final movement = Movement(
      amount: amount,
      date: date ?? DateTime.now(),
      account: normalizedAccount,
      category: normalizedCategory,
    );
    await _repository.save(movement);
    return movement;
  }
}
