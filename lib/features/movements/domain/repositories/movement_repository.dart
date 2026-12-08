import '../entities/movement.dart';

/// Acceso al almacenamiento de movimientos.
abstract interface class MovementRepository {
  /// Guarda un movimiento nuevo, conservando los ya registrados.
  Future<void> save(Movement movement);

  /// Devuelve los movimientos registrados, en el orden en que se guardaron.
  Future<List<Movement>> getAll();
}
