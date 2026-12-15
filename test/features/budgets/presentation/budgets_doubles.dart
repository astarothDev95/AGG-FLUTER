import 'dart:async';

import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/budgets/domain/entities/savings_goal.dart';
import 'package:agg/features/budgets/domain/repositories/budget_repository.dart';
import 'package:agg/features/budgets/domain/repositories/savings_goal_repository.dart';
import 'package:agg/features/budgets/presentation/use_cases/load_budget_page_data_use_case.dart';
import 'package:agg/features/budgets/presentation/use_cases/save_budget_limit_use_case.dart';
import 'package:agg/features/budgets/presentation/use_cases/save_savings_goal_use_case.dart';
import 'package:agg/features/budgets/presentation/view_models/budget_view_model.dart';
import 'package:agg/features/finance/domain/use_cases/calculate_budget_progress_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/calculate_savings_goal_progress_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/get_monthly_summary_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/use_cases/get_remote_movements_use_case.dart';

import '../../home/doubles/home_doubles.dart';

/// Doble escrito a mano de [BudgetRepository]: sin red, con upsert sin duplicar.
class FakeBudgetRepository implements BudgetRepository {
  final List<Budget> budgets = <Budget>[];
  final List<Object> getAllFailures = <Object>[];
  final List<Object> upsertFailures = <Object>[];
  final List<({String? categoryId, Money limit})> upsertCalls =
      <({String? categoryId, Money limit})>[];
  Completer<void>? getAllGate;
  Completer<void>? upsertGate;
  int getAllCalls = 0;

  @override
  Future<List<Budget>> getAll() async {
    getAllCalls++;
    await getAllGate?.future;
    if (getAllFailures.isNotEmpty) {
      throw getAllFailures.removeAt(0);
    }
    return List<Budget>.unmodifiable(budgets);
  }

  @override
  Future<Budget> upsert({String? categoryId, required Money limit}) async {
    upsertCalls.add((categoryId: categoryId, limit: limit));
    await upsertGate?.future;
    if (upsertFailures.isNotEmpty) {
      throw upsertFailures.removeAt(0);
    }
    final index =
        budgets.indexWhere((budget) => budget.categoryId == categoryId);
    if (index >= 0) {
      final updated = Budget(
        id: budgets[index].id,
        categoryId: categoryId,
        limit: limit,
      );
      budgets[index] = updated;
      return updated;
    }
    final created = Budget(
      id: 'budget-${budgets.length + 1}',
      categoryId: categoryId,
      limit: limit,
    );
    budgets.add(created);
    return created;
  }
}

/// Doble escrito a mano de [SavingsGoalRepository]: sin red.
class FakeSavingsGoalRepository implements SavingsGoalRepository {
  SavingsGoal? latest;
  final List<Object> getLatestFailures = <Object>[];
  final List<Object> upsertFailures = <Object>[];
  final List<({String name, Money target})> upsertCalls =
      <({String name, Money target})>[];
  Completer<void>? getLatestGate;
  Completer<void>? upsertGate;
  int getLatestCalls = 0;

  @override
  Future<SavingsGoal?> getLatest() async {
    getLatestCalls++;
    await getLatestGate?.future;
    if (getLatestFailures.isNotEmpty) {
      throw getLatestFailures.removeAt(0);
    }
    return latest;
  }

  @override
  Future<SavingsGoal> upsert({
    required String name,
    required Money target,
  }) async {
    upsertCalls.add((name: name, target: target));
    await upsertGate?.future;
    if (upsertFailures.isNotEmpty) {
      throw upsertFailures.removeAt(0);
    }
    final saved = SavingsGoal(
      name: name,
      target: target,
      createdAt: latest?.createdAt ?? DateTime(2026, 5, 1),
    );
    latest = saved;
    return saved;
  }
}

/// Arma los casos de uso y el ViewModel sobre dobles escritos a mano (S17).
class BudgetHarness {
  final FakeBudgetRepository budgetRepository = FakeBudgetRepository();
  final FakeSavingsGoalRepository savingsGoalRepository =
      FakeSavingsGoalRepository();
  final FakeCategoryRepository categoryRepository = FakeCategoryRepository();
  final FakeRemoteMovementRepository movementRepository =
      FakeRemoteMovementRepository();

  late final LoadBudgetPageDataUseCase loadUseCase =
      LoadBudgetPageDataUseCase(
    budgetRepository: budgetRepository,
    savingsGoalRepository: savingsGoalRepository,
    categoryRepository: categoryRepository,
    getRemoteMovements: GetRemoteMovementsUseCase(movementRepository),
    getMonthlySummary: GetMonthlySummaryUseCase(),
    calculateBudgetProgress: CalculateBudgetProgressUseCase(),
    calculateSavingsGoalProgress: CalculateSavingsGoalProgressUseCase(),
  );

  late final SaveBudgetLimitUseCase saveBudgetUseCase =
      SaveBudgetLimitUseCase(budgetRepository);
  late final SaveSavingsGoalUseCase saveGoalUseCase =
      SaveSavingsGoalUseCase(savingsGoalRepository);

  BudgetViewModel buildViewModel({DateTime? now}) => BudgetViewModel(
        loadUseCase: loadUseCase,
        saveBudgetUseCase: saveBudgetUseCase,
        saveGoalUseCase: saveGoalUseCase,
        now: () => now ?? DateTime(2026, 5, 20),
      );
}
