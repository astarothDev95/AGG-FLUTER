import 'package:agg/features/movements/domain/entities/registered_movement.dart';

/// Movimientos de un mismo mes calendario, del más reciente al más viejo (S8).
class HistoryMonthGroup {
  const HistoryMonthGroup({required this.month, required this.movements});

  /// Primer día del mes que agrupa.
  final DateTime month;

  final List<RegisteredMovement> movements;
}
