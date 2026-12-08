import '../entities/registered_movement.dart';
import '../repositories/remote_movement_repository.dart';

/// Consulta los movimientos registrados en el servicio remoto.
class GetRemoteMovementsUseCase {
  GetRemoteMovementsUseCase(this._repository);

  final RemoteMovementRepository _repository;

  Future<List<RegisteredMovement>> call() => _repository.getAll();
}
