import '../../domain/entities/movement.dart';
import '../../domain/repositories/movement_repository.dart';
import '../datasources/movement_local_data_source.dart';
import '../models/movement_model.dart';

/// Implementación local de [MovementRepository].
class LocalMovementRepository implements MovementRepository {
  LocalMovementRepository(this._dataSource);

  final MovementLocalDataSource _dataSource;

  @override
  Future<List<Movement>> getAll() async {
    final models = _dataSource.read();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<void> save(Movement movement) async {
    final updated = <MovementModel>[
      ..._dataSource.read(),
      MovementModel.fromEntity(movement),
    ];
    await _dataSource.write(updated);
  }
}
