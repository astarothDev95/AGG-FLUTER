import 'package:agg/core/remote/remote_client.dart';

/// Cliente remoto en memoria para probar rutas y recargas sin red (S17).
class RoutingRemoteClient implements RemoteClient {
  RoutingRemoteClient({Map<String, List<Map<String, Object?>>>? rows})
      : rows = rows ?? <String, List<Map<String, Object?>>>{};

  final Map<String, List<Map<String, Object?>>> rows;
  final Map<String, int> selectCounts = <String, int>{};
  int _nextId = 1;

  @override
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
    Map<String, Object> filters = const <String, Object>{},
    RemoteSort? sort,
  }) async {
    selectCounts[table] = (selectCounts[table] ?? 0) + 1;
    Iterable<Map<String, Object?>> result =
        rows[table] ?? const <Map<String, Object?>>[];
    if (filters.isNotEmpty) {
      result = result.where(
        (row) => filters.entries.every((entry) => row[entry.key] == entry.value),
      );
    }
    final copied = result.map((row) => Map<String, Object?>.from(row)).toList();
    if (sort != null) {
      copied.sort((a, b) {
        final comparison = '${a[sort.column]}'.compareTo('${b[sort.column]}');
        return sort.ascending ? comparison : -comparison;
      });
    }
    return copied;
  }

  @override
  Future<Map<String, Object?>> insert(
    String table,
    Map<String, Object?> values,
  ) async {
    final row = Map<String, Object?>.from(values);
    row['id'] = '$table-new-${_nextId++}';
    if (table == 'movements' || table == 'savings_goals') {
      row['created_at'] = DateTime.now().toUtc().toIso8601String();
    }
    rows.putIfAbsent(table, () => <Map<String, Object?>>[]).add(row);
    return Map<String, Object?>.from(row);
  }

  @override
  Future<Map<String, Object?>> updateById(
    String table,
    String id,
    Map<String, Object?> values,
  ) async {
    final list = rows[table] ?? <Map<String, Object?>>[];
    final index = list.indexWhere((row) => row['id'] == id);
    if (index < 0) {
      throw StateError('Fila inexistente: $table/$id');
    }
    list[index] = <String, Object?>{...list[index], ...values, 'id': id};
    return Map<String, Object?>.from(list[index]);
  }

  @override
  Future<void> deleteById(String table, String id) async {
    rows[table]?.removeWhere((row) => row['id'] == id);
  }
}

Map<String, Object?> routingCategoryRow({
  required String id,
  required String name,
  String type = 'expense',
  String iconKey = 'FOOD',
  int colour = 0xFFF5A623,
  bool isDefault = true,
}) =>
    <String, Object?>{
      'id': id,
      'name': name,
      'type': type,
      'icon_key': iconKey,
      'colour': colour,
      'is_default': isDefault,
    };

Map<String, Object?> routingAccountRow({
  required String id,
  required String name,
}) =>
    <String, Object?>{'id': id, 'name': name};

Map<String, Object?> routingMovementRow({
  required String id,
  required String categoryId,
  required String type,
  required String amount,
  required DateTime date,
  String accountId = 'a1',
  String? description,
}) =>
    <String, Object?>{
      'id': id,
      'account_id': accountId,
      'category_id': categoryId,
      'type': type,
      'description': description,
      'amount': amount,
      'occurred_at': date.toUtc().toIso8601String(),
      'created_at': date.toUtc().toIso8601String(),
    };
