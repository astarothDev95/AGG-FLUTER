import 'dart:async';

import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/accounts/domain/repositories/account_repository.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';

Category transactionCategory({
  required String id,
  required String name,
  CategoryType type = CategoryType.expense,
  CategoryIcon iconKey = CategoryIcon.food,
  int colour = 0xFFF5A623,
  bool isDefault = true,
}) =>
    Category(
      id: id,
      name: name,
      type: type,
      iconKey: iconKey,
      colour: colour,
      isDefault: isDefault,
    );

Account transactionAccount({required String id, required String name}) =>
    Account(id: id, name: name);

RegisteredMovement transactionMovement({
  required String id,
  required String categoryId,
  required CategoryType type,
  required int cents,
  String accountId = 'a1',
  String? description,
  DateTime? date,
}) =>
    RegisteredMovement(
      id: id,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      description: description,
      amount: Money.fromCents(cents),
      date: date ?? DateTime(2026, 5, 20),
    );

class FakeTransactionCategoryRepository implements CategoryRepository {
  final List<Category> categories = <Category>[];
  final List<Object> getAllFailures = <Object>[];
  final List<Object> createFailures = <Object>[];
  final List<Map<String, Object?>> createCalls = <Map<String, Object?>>[];
  Completer<void>? getAllGate;
  int getAllCalls = 0;
  int createCallsCount = 0;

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
    createCallsCount++;
    createCalls.add(<String, Object?>{
      'name': name,
      'type': type,
      'iconKey': iconKey,
      'colour': colour,
    });
    if (createFailures.isNotEmpty) {
      throw createFailures.removeAt(0);
    }
    final created = transactionCategory(
      id: 'category-new-$createCallsCount',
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
  Future<void> delete(String id) async {}
}

class FakeTransactionAccountRepository implements AccountRepository {
  final List<Account> accounts = <Account>[];
  final List<Object> getAllFailures = <Object>[];
  final List<Object> createFailures = <Object>[];
  final List<String> createNames = <String>[];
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
    final created = transactionAccount(
      id: 'account-new-${createNames.length}',
      name: name,
    );
    accounts.add(created);
    return created;
  }

  @override
  Future<void> delete(String id) async {}
}

class FakeTransactionMovementRepository implements RemoteMovementRepository {
  final List<RegisteredMovement> movements = <RegisteredMovement>[];
  final List<Object> getAllFailures = <Object>[];
  final List<Object> registerFailures = <Object>[];
  final List<Object> updateFailures = <Object>[];
  final List<Map<String, Object?>> registerCalls = <Map<String, Object?>>[];
  final List<Map<String, Object?>> updateCalls = <Map<String, Object?>>[];
  Completer<void>? getAllGate;
  Completer<void>? registerGate;
  Completer<void>? updateGate;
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
  }) async {
    registerCalls.add(<String, Object?>{
      'accountId': accountId,
      'categoryId': categoryId,
      'type': type,
      'amount': amount,
      'description': description,
      'date': date,
    });
    await registerGate?.future;
    if (registerFailures.isNotEmpty) {
      throw registerFailures.removeAt(0);
    }
    return RegisteredMovement(
      id: 'movement-new-${registerCalls.length}',
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      description: description,
      amount: amount,
      date: date,
    );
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
    updateCalls.add(<String, Object?>{
      'id': id,
      'accountId': accountId,
      'categoryId': categoryId,
      'type': type,
      'amount': amount,
      'description': description,
      'date': date,
    });
    await updateGate?.future;
    if (updateFailures.isNotEmpty) {
      throw updateFailures.removeAt(0);
    }
    return RegisteredMovement(
      id: id,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      description: description,
      amount: amount,
      date: date,
    );
  }

  @override
  Future<void> deleteById(String id) async {}
}
