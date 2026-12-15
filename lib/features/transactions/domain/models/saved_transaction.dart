import 'package:agg/features/movements/domain/entities/registered_movement.dart';

/// Resultado de guardar una transacción para evaluar alertas de presupuesto
/// (S10): el movimiento guardado y, si fue edición, el movimiento anterior.
class SavedTransaction {
  const SavedTransaction({required this.movement, this.previous});

  final RegisteredMovement movement;
  final RegisteredMovement? previous;
}
