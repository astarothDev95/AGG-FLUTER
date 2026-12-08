import 'package:agg/core/remote/remote_client.dart';

import '../../domain/entities/registered_movement.dart';
import '../../domain/repositories/remote_movement_repository.dart';

/// Implementación remota de [RemoteMovementRepository].
class RemoteClientMovementRepository implements RemoteMovementRepository {
  RemoteClientMovementRepository(this._client);

  /// Tabla del esquema (`supabase/schema.sql`) que respalda la entidad
  /// transaccional.
  static const String _table = 'movements';

  final RemoteClient _client;

  @override
  Future<List<RegisteredMovement>> getAll() async {
    final rows = await _client.selectAll(
      _table,
      sort: const RemoteSort('occurred_at', ascending: false),
    );
    return rows.map(_toMovement).toList(growable: false);
  }

  @override
  Future<RegisteredMovement> register({
    required String accountId,
    required String categoryId,
    required double amount,
    required DateTime date,
  }) async {
    final row = await _client.insert(_table, <String, Object?>{
      'account_id': accountId,
      'category_id': categoryId,
      // El esquema guarda el importe en `numeric(12,2)`: se envía como texto con
      // dos decimales para no perder exactitud con un `double` intermedio.
      'amount': amount.toStringAsFixed(2),
      'occurred_at': date.toUtc().toIso8601String(),
    });
    return _toMovement(row);
  }

  /// Mapea una fila del servicio a la entidad; `user_id` y `created_at` no forman
  /// parte de la entidad y se descartan acá.
  static RegisteredMovement _toMovement(Map<String, Object?> row) =>
      RegisteredMovement(
        id: row['id']! as String,
        accountId: row['account_id']! as String,
        categoryId: row['category_id']! as String,
        amount: _amount(row['amount']),
        date: DateTime.parse(row['occurred_at']! as String).toLocal(),
      );

  /// El servicio entrega el `numeric` como número JSON; un valor de otro tipo
  /// indica una fila ilegible, no un importe cero.
  static double _amount(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    throw FormatException('Importe ilegible en la fila del movimiento.', value);
  }
}
