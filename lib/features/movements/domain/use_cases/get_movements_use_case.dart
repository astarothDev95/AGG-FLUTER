import '../entities/movement.dart';
import '../repositories/movement_repository.dart';

/// Consulta los movimientos registrados.
class GetMovementsUseCase {
  GetMovementsUseCase(this._repository);

  final MovementRepository _repository;

  Future<List<Movement>> call() => _repository.getAll();
}
