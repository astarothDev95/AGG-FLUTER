import 'dart:async';

import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';

/// Doble escrito a mano del cliente remoto: sin red y sin paquetes de mocking.
class FakeRemoteClient implements RemoteClient {
  FakeRemoteClient({Map<String, List<Map<String, Object?>>>? rows})
      : rowsByTable = rows ?? <String, List<Map<String, Object?>>>{};

  final Map<String, List<Map<String, Object?>>> rowsByTable;

  /// Fallos encolados para [selectAll]: cada elemento se lanza en orden.
  final List<Object> selectFailures = <Object>[];

  /// Si está presente, [selectAll] espera a que se complete antes de responder.
  Completer<void>? gate;

  int selectCalls = 0;

  @override
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
    Map<String, Object> filters = const <String, Object>{},
    RemoteSort? sort,
  }) async {
    selectCalls++;
    final pendingGate = gate;
    if (pendingGate != null) {
      await pendingGate.future;
    }
    if (selectFailures.isNotEmpty) {
      final failure = selectFailures.removeAt(0);
      throw failure;
    }
    Iterable<Map<String, Object?>> rows =
        rowsByTable[table] ?? const <Map<String, Object?>>[];
    if (filters.isNotEmpty) {
      rows = rows.where(
        (row) => filters.entries.every(
          (entry) => row[entry.key] == entry.value,
        ),
      );
    }
    final result =
        rows.map((row) => Map<String, Object?>.from(row)).toList();
    if (sort != null) {
      result.sort((a, b) {
        final left = a[sort.column];
        final right = b[sort.column];
        final comparison = '$left'.compareTo('$right');
        return sort.ascending ? comparison : -comparison;
      });
    }
    return List<Map<String, Object?>>.unmodifiable(result);
  }

  @override
  Future<Map<String, Object?>> insert(
    String table,
    Map<String, Object?> values,
  ) =>
      throw UnimplementedError('El doble no inserta.');

  @override
  Future<Map<String, Object?>> updateById(
    String table,
    String id,
    Map<String, Object?> values,
  ) =>
      throw UnimplementedError('El doble no actualiza.');

  @override
  Future<void> deleteById(String table, String id) =>
      throw UnimplementedError('El doble no elimina.');
}

Map<String, Object?> movementRow({
  required String id,
  required String categoryId,
  required String type,
  required String amount,
  required DateTime date,
  String accountId = 'a1',
  String? description,
  DateTime? createdAt,
}) =>
    <String, Object?>{
      'id': id,
      'account_id': accountId,
      'category_id': categoryId,
      'type': type,
      'description': description,
      'amount': amount,
      'occurred_at': date.toUtc().toIso8601String(),
      'created_at': (createdAt ?? date).toUtc().toIso8601String(),
    };

Map<String, Object?> categoryRow({
  required String id,
  required String name,
  required String type,
  String iconKey = 'OTHER',
  int colour = 0xFF90A4AE,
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

/// Doble escrito a mano de [RemoteMovementRepository].
class FakeRemoteMovementRepository implements RemoteMovementRepository {
  final List<RegisteredMovement> movements = <RegisteredMovement>[];

  /// Respuestas encoladas para [getAll]: listas o excepciones. Cuando se vacía
  /// devuelve [movements].
  final List<Object> getAllResponses = <Object>[];

  Completer<void>? gate;
  int getAllCalls = 0;

  @override
  Future<List<RegisteredMovement>> getAll() async {
    getAllCalls++;
    final pendingGate = gate;
    if (pendingGate != null) {
      await pendingGate.future;
    }
    if (getAllResponses.isNotEmpty) {
      final response = getAllResponses.removeAt(0);
      if (response is Exception) {
        throw response;
      }
      return List<RegisteredMovement>.unmodifiable(
        response as List<RegisteredMovement>,
      );
    }
    return List<RegisteredMovement>.unmodifiable(movements);
  }

  @override
  Future<RegisteredMovement> register({
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  }) =>
      throw UnimplementedError('El doble no registra.');

  @override
  Future<RegisteredMovement> updateById({
    required String id,
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  }) =>
      throw UnimplementedError('El doble no actualiza.');

  @override
  Future<void> deleteById(String id) =>
      throw UnimplementedError('El doble no elimina.');
}

/// Doble escrito a mano de [CategoryRepository].
class FakeCategoryRepository implements CategoryRepository {
  final List<Category> categories = <Category>[];
  final List<Object> getAllResponses = <Object>[];
  int getAllCalls = 0;

  @override
  Future<List<Category>> getAll() async {
    getAllCalls++;
    if (getAllResponses.isNotEmpty) {
      final response = getAllResponses.removeAt(0);
      if (response is Exception) {
        throw response;
      }
      return List<Category>.unmodifiable(response as List<Category>);
    }
    return List<Category>.unmodifiable(categories);
  }

  @override
  Future<Category> create({
    required String name,
    required CategoryType type,
    required CategoryIcon iconKey,
    required int colour,
  }) =>
      throw UnimplementedError('El doble no crea.');

  @override
  Future<void> delete(String id) =>
      throw UnimplementedError('El doble no elimina.');
}
