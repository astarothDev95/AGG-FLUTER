import '../failures/invalid_movement_exception.dart';
import '../repositories/remote_movement_repository.dart';

/// Elimina un movimiento existente en el servicio remoto (S8).
class DeleteRemoteMovementUseCase {
  DeleteRemoteMovementUseCase(this._repository);

  final RemoteMovementRepository _repository;

  Future<void> call({required String id}) async {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw const InvalidMovementException('El movimiento es obligatorio.');
    }
    await _repository.deleteById(normalizedId);
  }
}
