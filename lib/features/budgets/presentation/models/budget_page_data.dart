import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/models/budget_progress.dart';
import 'package:agg/features/finance/domain/models/savings_goal_progress.dart';
import 'package:agg/features/finance/domain/values/money.dart';

/// Límite y avance del mes de una categoría de egreso (S9).
class BudgetCategoryProgress {
  const BudgetCategoryProgress({
    required this.category,
    required this.limit,
    required this.progress,
  });

  final Category category;
  final Money limit;
  final BudgetProgress progress;
}

/// Datos visibles del presupuesto y la meta de ahorro (S9).
class BudgetPageData {
  const BudgetPageData({
    required this.generalSpent,
    required this.generalLimit,
    required this.generalProgress,
    required this.categoryBudgets,
    required this.expenseCategories,
    required this.goalName,
    required this.goalProgress,
  });

  final Money generalSpent;
  final Money? generalLimit;
  final BudgetProgress generalProgress;
  final List<BudgetCategoryProgress> categoryBudgets;
  final List<Category> expenseCategories;
  final String? goalName;
  final SavingsGoalProgress? goalProgress;

  /// `true` cuando el usuario ya configuró al menos un límite o una meta.
  bool get hasConfiguration =>
      generalLimit != null ||
      categoryBudgets.isNotEmpty ||
      goalProgress != null;
}
