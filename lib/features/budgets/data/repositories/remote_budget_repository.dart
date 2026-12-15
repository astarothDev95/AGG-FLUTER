import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/features/finance/domain/values/money.dart';

import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../wire_money.dart';

/// Implementación remota de [BudgetRepository] sobre la tabla `budgets`.
class RemoteBudgetRepository implements BudgetRepository {
  RemoteBudgetRepository(this._client);

  static const String _table = 'budgets';

  final RemoteClient _client;

  @override
  Future<List<Budget>> getAll() async {
    final rows = await _client.selectAll(_table);
    return rows.map(_toBudget).toList(growable: false);
  }

  @override
  Future<Budget> upsert({String? categoryId, required Money limit}) async {
    final rows = await _client.selectAll(_table);
    Map<String, Object?>? existing;
    for (final row in rows) {
      if ((row['category_id'] as String?) == categoryId) {
        existing = row;
        break;
      }
    }
    final values = <String, Object?>{'limit_amount': limit.format()};
    if (existing != null) {
      final row = await _client.updateById(
        _table,
        existing['id']! as String,
        values,
      );
      return _toBudget(row);
    }
    final row = await _client.insert(_table, <String, Object?>{
      'category_id': categoryId,
      ...values,
    });
    return _toBudget(row);
  }

  /// `user_id` lo completa el servicio con `auth.uid()` y se descarta al leer.
  static Budget _toBudget(Map<String, Object?> row) => Budget(
        id: row['id']! as String,
        categoryId: row['category_id'] as String?,
        limit: parseWireMoney(row['limit_amount']),
      );
}
