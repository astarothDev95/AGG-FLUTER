import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/features/finance/domain/values/money.dart';

import '../../domain/entities/savings_goal.dart';
import '../../domain/repositories/savings_goal_repository.dart';
import '../wire_money.dart';

/// Implementación remota de [SavingsGoalRepository] sobre `savings_goals`.
class RemoteSavingsGoalRepository implements SavingsGoalRepository {
  RemoteSavingsGoalRepository(this._client);

  static const String _table = 'savings_goals';

  final RemoteClient _client;

  @override
  Future<SavingsGoal?> getLatest() async {
    final latest = await _latestRow();
    return latest == null ? null : _toGoal(latest);
  }

  @override
  Future<SavingsGoal> upsert({
    required String name,
    required Money target,
  }) async {
    final latest = await _latestRow();
    final values = <String, Object?>{
      'name': name,
      'target_amount': target.format(),
    };
    if (latest != null) {
      final row = await _client.updateById(
        _table,
        latest['id']! as String,
        values,
      );
      return _toGoal(row);
    }
    final row = await _client.insert(_table, values);
    return _toGoal(row);
  }

  /// La base permite varias filas por usuario; se elige la de `created_at` más
  /// reciente sin depender del orden que entregue el servicio.
  Future<Map<String, Object?>?> _latestRow() async {
    final rows = await _client.selectAll(
      _table,
      sort: const RemoteSort('created_at', ascending: false),
    );
    Map<String, Object?>? latest;
    DateTime? latestCreatedAt;
    for (final row in rows) {
      final createdAt = DateTime.parse(row['created_at']! as String);
      if (latestCreatedAt == null || createdAt.isAfter(latestCreatedAt)) {
        latest = row;
        latestCreatedAt = createdAt;
      }
    }
    return latest;
  }

  /// `user_id` lo completa el servicio con `auth.uid()` y se descarta al leer.
  static SavingsGoal _toGoal(Map<String, Object?> row) => SavingsGoal(
        name: row['name']! as String,
        target: parseWireMoney(row['target_amount']),
        createdAt: DateTime.parse(row['created_at']! as String),
      );
}
