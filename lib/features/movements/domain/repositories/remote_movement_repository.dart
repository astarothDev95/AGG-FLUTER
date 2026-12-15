import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';

import '../entities/registered_movement.dart';

/// Registro y consulta de movimientos en el servicio remoto (S3).
///
/// Es el contrato del repositorio remoto; la etapa local sigue usando
/// `MovementRepository` hasta que T11 retire el almacenamiento en el dispositivo.
abstract interface class RemoteMovementRepository {
  /// Registra un movimiento relacionado con una cuenta y una categoría existentes
  /// y devuelve el movimiento tal como quedó guardado.
  Future<RegisteredMovement> register({
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  });

  /// Devuelve los movimientos registrados: fecha calendario más reciente
  /// primero y, a igual fecha, el creado más recientemente primero.
  Future<List<RegisteredMovement>> getAll();

  /// Actualiza por [id] un movimiento existente y devuelve la fila guardada.
  Future<RegisteredMovement> updateById({
    required String id,
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  });

  /// Elimina por [id] un movimiento existente.
  Future<void> deleteById(String id);
}
