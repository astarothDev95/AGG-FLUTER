import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/models/savings_goal_progress.dart';
import 'package:agg/features/finance/domain/use_cases/calculate_budget_progress_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/calculate_savings_goal_progress_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/get_monthly_summary_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/use_cases/get_remote_movements_use_case.dart';

import '../../domain/repositories/budget_repository.dart';
import '../../domain/repositories/savings_goal_repository.dart';
import '../models/budget_page_data.dart';

/// Carga el presupuesto y la meta desde el servicio remoto (S9, S13).
class LoadBudgetPageDataUseCase {
  const LoadBudgetPageDataUseCase({
    required this._budgetRepository,
    required this._savingsGoalRepository,
    required this._categoryRepository,
    required this._getRemoteMovements,
    required this._getMonthlySummary,
    required this._calculateBudgetProgress,
    required this._calculateSavingsGoalProgress,
  });

  final BudgetRepository _budgetRepository;
  final SavingsGoalRepository _savingsGoalRepository;
  final CategoryRepository _categoryRepository;
  final GetRemoteMovementsUseCase _getRemoteMovements;
  final GetMonthlySummaryUseCase _getMonthlySummary;
  final CalculateBudgetProgressUseCase _calculateBudgetProgress;
  final CalculateSavingsGoalProgressUseCase _calculateSavingsGoalProgress;

  Future<BudgetPageData> call({required DateTime month}) async {
    final budgets = await _budgetRepository.getAll();
    final goal = await _savingsGoalRepository.getLatest();
    final allCategories = await _categoryRepository.getAll();
    final remoteMovements = await _getRemoteMovements();

    final transactions = remoteMovements
        .map(_toFinanceTransaction)
        .toList(growable: false);
    final summary = _getMonthlySummary(transactions, month: month);
    final spentByCategory = <String, Money>{
      for (final item in summary.expensesByCategory)
        item.categoryId: item.total,
    };
    final categoriesById = <String, Category>{
      for (final category in allCategories) category.id: category,
    };
    final expenseCategories = List<Category>.unmodifiable(
      allCategories.where((category) => category.type == CategoryType.expense),
    );

    Budget? generalBudget;
    for (final budget in budgets) {
      if (budget.categoryId == null) {
        generalBudget = budget;
        break;
      }
    }
    final generalLimit = generalBudget?.limit;
    final generalProgress = _calculateBudgetProgress(
      limit: generalLimit ?? const Money.fromCents(0),
      spent: summary.expense,
    );

    final categoryBudgets = <BudgetCategoryProgress>[];
    for (final budget in budgets) {
      final categoryId = budget.categoryId;
      if (categoryId == null) {
        continue;
      }
      final category = categoriesById[categoryId];
      if (category == null || category.type != CategoryType.expense) {
        continue;
      }
      categoryBudgets.add(
        BudgetCategoryProgress(
          category: category,
          limit: budget.limit,
          progress: _calculateBudgetProgress(
            limit: budget.limit,
            spent: spentByCategory[categoryId] ?? const Money.fromCents(0),
          ),
        ),
      );
    }

    SavingsGoalProgress? goalProgress;
    if (goal != null) {
      goalProgress = _calculateSavingsGoalProgress(
        transactions: transactions,
        target: goal.target,
      );
    }

    return BudgetPageData(
      generalSpent: summary.expense,
      generalLimit: generalLimit,
      generalProgress: generalProgress,
      categoryBudgets: List<BudgetCategoryProgress>.unmodifiable(
        categoryBudgets,
      ),
      expenseCategories: expenseCategories,
      goalName: goal?.name,
      goalProgress: goalProgress,
    );
  }

  static FinanceTransaction _toFinanceTransaction(
    RegisteredMovement movement,
  ) =>
      FinanceTransaction(
        type: movement.type == CategoryType.income
            ? FinanceTransactionType.income
            : FinanceTransactionType.expense,
        amount: movement.amount,
        categoryId: movement.categoryId,
        date: movement.date,
      );
}
