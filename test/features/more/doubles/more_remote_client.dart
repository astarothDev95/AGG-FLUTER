import 'dart:async';

import 'package:agg/core/remote/remote_client.dart';

import '../../../app/doubles/routing_remote_client.dart';

/// Cliente remoto en memoria con fallos y compuertas por tabla (S17).
class MoreRemoteClient extends RoutingRemoteClient {
  MoreRemoteClient({super.rows});

  final Map<String, List<Object>> selectFailures =
      <String, List<Object>>{};
  final Map<String, Completer<void>> selectGates =
      <String, Completer<void>>{};
  final List<Object> insertFailures = <Object>[];
  final List<Object> deleteFailures = <Object>[];
  final List<String> deletedIds = <String>[];
  final List<Map<String, Object?>> lastInserts = <Map<String, Object?>>[];

  @override
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
    Map<String, Object> filters = const <String, Object>{},
    RemoteSort? sort,
  }) async {
    final gate = selectGates[table];
    if (gate != null) {
      await gate.future;
    }
    final queue = selectFailures[table];
    if (queue != null && queue.isNotEmpty) {
      throw queue.removeAt(0);
    }
    return super.selectAll(table, filters: filters, sort: sort);
  }

  @override
  Future<Map<String, Object?>> insert(
    String table,
    Map<String, Object?> values,
  ) async {
    lastInserts.add(<String, Object?>{'table': table, ...values});
    if (insertFailures.isNotEmpty) {
      throw insertFailures.removeAt(0);
    }
    final row = await super.insert(table, values);
    if (table == 'categories' && !row.containsKey('is_default')) {
      row['is_default'] = false;
      final stored = rows['categories']!
          .lastWhere((item) => item['id'] == row['id']);
      stored['is_default'] = false;
    }
    return row;
  }

  @override
  Future<void> deleteById(String table, String id) async {
    if (deleteFailures.isNotEmpty) {
      throw deleteFailures.removeAt(0);
    }
    deletedIds.add('$table:$id');
    await super.deleteById(table, id);
  }
}
