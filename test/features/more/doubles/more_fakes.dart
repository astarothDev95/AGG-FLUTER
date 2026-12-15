import 'dart:async';

import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/accounts/domain/repositories/account_repository.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';

/// Doble escrito a mano de [CategoryRepository] para Más (S17).
class FakeMoreCategoryRepository implements CategoryRepository {
  final List<Category> categories = <Category>[];
  final List<Object> getAllFailures = <Object>[];
  final List<Object> createFailures = <Object>[];
  final List<Object> deleteFailures = <Object>[];
  final List<Map<String, Object?>> createCalls = <Map<String, Object?>>[];
  final List<String> deleteCalls = <String>[];
  Completer<void>? getAllGate;
  int getAllCalls = 0;

  @override
  Future<List<Category>> getAll() async {
    getAllCalls++;
    await getAllGate?.future;
    if (getAllFailures.isNotEmpty) {
      throw getAllFailures.removeAt(0);
    }
    return List<Category>.unmodifiable(categories);
  }

  @override
  Future<Category> create({
    required String name,
    required CategoryType type,
    required CategoryIcon iconKey,
    required int colour,
  }) async {
    createCalls.add(<String, Object?>{
      'name': name,
      'type': type,
      'iconKey': iconKey,
      'colour': colour,
    });
    if (createFailures.isNotEmpty) {
      throw createFailures.removeAt(0);
    }
    final created = Category(
      id: 'category-new-${createCalls.length}',
      name: name,
      type: type,
      iconKey: iconKey,
      colour: colour,
      isDefault: false,
    );
    categories.add(created);
    return created;
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls.add(id);
    if (deleteFailures.isNotEmpty) {
      throw deleteFailures.removeAt(0);
    }
    categories.removeWhere((category) => category.id == id);
  }
}

/// Doble escrito a mano de [AccountRepository] para Más (S17).
class FakeMoreAccountRepository implements AccountRepository {
  final List<Account> accounts = <Account>[];
  final List<Object> getAllFailures = <Object>[];
  final List<Object> createFailures = <Object>[];
  final List<Object> deleteFailures = <Object>[];
  final List<String> createNames = <String>[];
  final List<String> deleteCalls = <String>[];
  Completer<void>? getAllGate;
  int getAllCalls = 0;

  @override
  Future<List<Account>> getAll() async {
    getAllCalls++;
    await getAllGate?.future;
    if (getAllFailures.isNotEmpty) {
      throw getAllFailures.removeAt(0);
    }
    return List<Account>.unmodifiable(accounts);
  }

  @override
  Future<Account> create({required String name}) async {
    createNames.add(name);
    if (createFailures.isNotEmpty) {
      throw createFailures.removeAt(0);
    }
    final created = Account(id: 'account-new-${createNames.length}', name: name);
    accounts.add(created);
    return created;
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls.add(id);
    if (deleteFailures.isNotEmpty) {
      throw deleteFailures.removeAt(0);
    }
    accounts.removeWhere((account) => account.id == id);
  }
}

/// Doble de sólo lectura de [RemoteMovementRepository] para Más (S17).
class FakeMoreMovementRepository implements RemoteMovementRepository {
  final List<RegisteredMovement> movements = <RegisteredMovement>[];
  final List<Object> getAllFailures = <Object>[];
  Completer<void>? getAllGate;
  int getAllCalls = 0;

  @override
  Future<List<RegisteredMovement>> getAll() async {
    getAllCalls++;
    await getAllGate?.future;
    if (getAllFailures.isNotEmpty) {
      throw getAllFailures.removeAt(0);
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
