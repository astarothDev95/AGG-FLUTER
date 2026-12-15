import 'package:agg/features/movements/domain/use_cases/delete_remote_movement_use_case.dart';

/// Confirma en el servicio remoto la eliminación de un movimiento (S8).
class DeleteHistoryMovementUseCase {
  DeleteHistoryMovementUseCase(this._deleteMovement);

  final DeleteRemoteMovementUseCase _deleteMovement;

  Future<void> call(String id) => _deleteMovement(id: id);
}
