import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';

import '../../domain/entities/registered_movement.dart';
import '../../domain/repositories/remote_movement_repository.dart';
import '../../domain/values/calendar_date.dart';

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
    final entries = rows.map(_toEntry).toList();
    entries.sort((a, b) {
      final byDate = b.movement.date.compareTo(a.movement.date);
      if (byDate != 0) {
        return byDate;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return entries
        .map((entry) => entry.movement)
        .toList(growable: false);
  }

  @override
  Future<RegisteredMovement> register({
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  }) async {
    final row = await _client.insert(
      _table,
      _values(
        accountId: accountId,
        categoryId: categoryId,
        type: type,
        description: description,
        amount: amount,
        date: date,
      ),
    );
    return _toMovement(row);
  }

  @override
  Future<RegisteredMovement> updateById({
    required String id,
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  }) async {
    final row = await _client.updateById(
      _table,
      id,
      _values(
        accountId: accountId,
        categoryId: categoryId,
        type: type,
        description: description,
        amount: amount,
        date: date,
      ),
    );
    return _toMovement(row);
  }

  @override
  Future<void> deleteById(String id) => _client.deleteById(_table, id);

  /// Columnas que se envían al crear o actualizar. `user_id` lo resuelve el
  /// servicio con `auth.uid()` y nunca viaja en la fila.
  static Map<String, Object?> _values({
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required String? description,
    required Money amount,
    required DateTime date,
  }) =>
      <String, Object?>{
        'account_id': accountId,
        'category_id': categoryId,
        'type': type.wireValue,
        'description': description,
        // El esquema guarda `numeric(12,2)`: viaja como texto exacto con dos
        // decimales, nunca como `double`.
        'amount': amount.format(),
        'occurred_at': CalendarDate.toWireInstant(date),
      };

  static _MovementEntry _toEntry(Map<String, Object?> row) => _MovementEntry(
        movement: _toMovement(row),
        createdAt: DateTime.parse(row['created_at']! as String),
      );

  /// Mapea una fila del servicio a la entidad; `user_id` y `created_at` se
  /// descartan acá (este último solo ordena la lista).
  static RegisteredMovement _toMovement(Map<String, Object?> row) =>
      RegisteredMovement(
        id: row['id']! as String,
        accountId: row['account_id']! as String,
        categoryId: row['category_id']! as String,
        type: CategoryType.fromWire(row['type']),
        description: row['description'] as String?,
        amount: _amount(row['amount']),
        date: CalendarDate.fromWireInstant(row['occurred_at']),
      );

  /// El servicio entrega el `numeric` como número JSON o texto; se convierte al
  /// [Money] exacto sin pasar por aritmética de punto flotante.
  static Money _amount(Object? value) {
    if (value is String) {
      return Money.parse(value);
    }
    if (value is num) {
      return Money.parse(value.toStringAsFixed(2));
    }
    throw FormatException('Importe ilegible en la fila del movimiento.', value);
  }
}

class _MovementEntry {
  const _MovementEntry({required this.movement, required this.createdAt});

  final RegisteredMovement movement;
  final DateTime createdAt;
}
