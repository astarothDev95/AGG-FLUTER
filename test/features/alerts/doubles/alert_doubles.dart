import 'package:agg/features/alerts/domain/models/budget_notification.dart';
import 'package:agg/features/alerts/domain/notification_port.dart';
import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/budgets/domain/repositories/budget_repository.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';
import 'package:agg/features/transactions/domain/models/saved_transaction.dart';

Category alertCategory({
  required String id,
  required String name,
  CategoryType type = CategoryType.expense,
}) =>
    Category(
      id: id,
      name: name,
      type: type,
      iconKey: CategoryIcon.food,
      colour: 0xFFF5A623,
      isDefault: true,
    );

Budget alertBudget({
  required String id,
  String? categoryId,
  int limitCents = 10000,
}) =>
    Budget(id: id, categoryId: categoryId, limit: Money.fromCents(limitCents));

RegisteredMovement alertMovement({
  required String id,
  String categoryId = 'food',
  CategoryType type = CategoryType.expense,
  int cents = 100,
  DateTime? date,
}) =>
    RegisteredMovement(
      id: id,
      accountId: 'a1',
      categoryId: categoryId,
      type: type,
      amount: Money.fromCents(cents),
      date: date ?? DateTime(2026, 10, 15),
    );

class FakeAlertBudgetRepository implements BudgetRepository {
  final List<Budget> budgets = <Budget>[];
  final List<Object> failures = <Object>[];

  @override
  Future<List<Budget>> getAll() async {
    if (failures.isNotEmpty) {
      throw failures.removeAt(0);
    }
    return List<Budget>.unmodifiable(budgets);
  }

  @override
  Future<Budget> upsert({String? categoryId, required Money limit}) =>
      throw UnimplementedError();
}

class FakeAlertCategoryRepository implements CategoryRepository {
  final List<Category> categories = <Category>[];
  final List<Object> failures = <Object>[];

  @override
  Future<List<Category>> getAll() async {
    if (failures.isNotEmpty) {
      throw failures.removeAt(0);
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
      throw UnimplementedError();

  @override
  Future<void> delete(String id) => throw UnimplementedError();
}

class FakeAlertMovementRepository implements RemoteMovementRepository {
  final List<RegisteredMovement> movements = <RegisteredMovement>[];
  final List<Object> failures = <Object>[];

  @override
  Future<List<RegisteredMovement>> getAll() async {
    if (failures.isNotEmpty) {
      throw failures.removeAt(0);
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
      throw UnimplementedError();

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
      throw UnimplementedError();

  @override
  Future<void> deleteById(String id) => throw UnimplementedError();
}

class FakeNotificationPort implements NotificationPort {
  bool permissionGranted = true;
  Object? permissionFailure;
  Object? showFailure;
  int permissionRequests = 0;
  final List<BudgetNotification> shown = <BudgetNotification>[];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (permissionFailure != null) {
      throw permissionFailure!;
    }
    return permissionGranted;
  }

  @override
  Future<void> show(BudgetNotification notification) async {
    if (showFailure != null) {
      throw showFailure!;
    }
    shown.add(notification);
  }
}

SavedTransaction alertSaved({
  required RegisteredMovement movement,
  RegisteredMovement? previous,
}) =>
    SavedTransaction(movement: movement, previous: previous);
