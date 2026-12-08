import '../entities/registered_movement.dart';

/// Registro y consulta de movimientos en el servicio remoto (S3).
///
/// Es el contrato del repositorio remoto; la etapa local sigue usando
/// `MovementRepository` hasta que T6 retire el almacenamiento en el dispositivo.
abstract interface class RemoteMovementRepository {
  /// Registra un movimiento relacionado con una cuenta y una categoría existentes
  /// y devuelve el movimiento tal como quedó guardado.
  Future<RegisteredMovement> register({
    required String accountId,
    required String categoryId,
    required double amount,
    required DateTime date,
  });

  /// Devuelve los movimientos registrados, del más reciente al más antiguo.
  Future<List<RegisteredMovement>> getAll();
}
