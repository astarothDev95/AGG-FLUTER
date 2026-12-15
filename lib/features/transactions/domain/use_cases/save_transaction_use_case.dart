import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/use_cases/register_remote_movement_use_case.dart';
import 'package:agg/features/movements/domain/use_cases/update_remote_movement_use_case.dart';

/// Guarda una transacción nueva o actualiza una existente en el servicio
/// remoto reutilizando los casos de uso de movimientos (S7, S13).
class SaveTransactionUseCase {
  const SaveTransactionUseCase({
    required this._register,
    required this._update,
  });

  final RegisterRemoteMovementUseCase _register;
  final UpdateRemoteMovementUseCase _update;

  Future<RegisteredMovement> call({
    String? id,
    required String amount,
    required String accountId,
    required String categoryId,
    required CategoryType type,
    String? description,
    required DateTime date,
  }) {
    final normalizedId = id?.trim();
    if (normalizedId != null && normalizedId.isNotEmpty) {
      return _update(
        id: normalizedId,
        amount: amount,
        accountId: accountId,
        categoryId: categoryId,
        type: type,
        description: description,
        date: date,
      );
    }
    return _register(
      amount: amount,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      description: description,
      date: date,
    );
  }
}
