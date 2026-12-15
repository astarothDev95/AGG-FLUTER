import 'dart:async';

import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/accounts/domain/repositories/account_repository.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/history/domain/use_cases/delete_history_movement_use_case.dart';
import 'package:agg/features/history/domain/use_cases/load_history_use_case.dart';
import 'package:agg/features/history/presentation/view_models/history_view_model.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';
import 'package:agg/features/movements/domain/use_cases/delete_remote_movement_use_case.dart';
import 'package:agg/features/movements/domain/use_cases/get_remote_movements_use_case.dart';

Category historyCategory({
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

Account historyAccount({required String id, required String name}) =>
    Account(id: id, name: name);

RegisteredMovement historyMovement({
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
      date: date ?? DateTime(2026, 12, 15),
    );

class FakeHistoryMovementRepository implements RemoteMovementRepository {
  final List<RegisteredMovement> movements = <RegisteredMovement>[];
  final List<Object> getAllFailures = <Object>[];
  final List<Object> deleteFailures = <Object>[];
  final List<String> deleteCalls = <String>[];
  Completer<void>? getAllGate;
  Completer<void>? deleteGate;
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
  Future<void> deleteById(String id) async {
    deleteCalls.add(id);
    await deleteGate?.future;
    if (deleteFailures.isNotEmpty) {
      throw deleteFailures.removeAt(0);
    }
    movements.removeWhere((movement) => movement.id == id);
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
}

class FakeHistoryCategoryRepository implements CategoryRepository {
  final List<Category> categories = <Category>[];
  final List<Object> getAllFailures = <Object>[];
  int getAllCalls = 0;

  @override
  Future<List<Category>> getAll() async {
    getAllCalls++;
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
  }) =>
      throw UnimplementedError('El doble no crea.');

  @override
  Future<void> delete(String id) =>
      throw UnimplementedError('El doble no elimina.');
}

class FakeHistoryAccountRepository implements AccountRepository {
  final List<Account> accounts = <Account>[];
  final List<Object> getAllFailures = <Object>[];
  int getAllCalls = 0;

  @override
  Future<List<Account>> getAll() async {
    getAllCalls++;
    if (getAllFailures.isNotEmpty) {
      throw getAllFailures.removeAt(0);
    }
    return List<Account>.unmodifiable(accounts);
  }

  @override
  Future<Account> create({required String name}) =>
      throw UnimplementedError('El doble no crea.');

  @override
  Future<void> delete(String id) =>
      throw UnimplementedError('El doble no elimina.');
}

/// Arma los casos de uso y el ViewModel del historial sobre dobles (S17).
class HistoryHarness {
  final FakeHistoryMovementRepository movementRepository =
      FakeHistoryMovementRepository();
  final FakeHistoryCategoryRepository categoryRepository =
      FakeHistoryCategoryRepository();
  final FakeHistoryAccountRepository accountRepository =
      FakeHistoryAccountRepository();

  late final LoadHistoryUseCase loadUseCase = LoadHistoryUseCase(
    movements: GetRemoteMovementsUseCase(movementRepository),
    categories: categoryRepository,
    accounts: accountRepository,
  );

  late final DeleteHistoryMovementUseCase deleteUseCase =
      DeleteHistoryMovementUseCase(
    DeleteRemoteMovementUseCase(movementRepository),
  );

  HistoryViewModel buildViewModel({void Function()? onDataChanged}) =>
      HistoryViewModel(
        loadUseCase: loadUseCase,
        deleteUseCase: deleteUseCase,
        onDataChanged: onDataChanged,
      );
}
