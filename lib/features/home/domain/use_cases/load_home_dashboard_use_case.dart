import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/use_cases/build_dashboard_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/compare_month_expenses_use_case.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';

import '../models/home_dashboard.dart';

/// Lee los movimientos y las categorías remotas y arma el tablero del inicio
/// con los casos de uso puros del dominio (S6, S13).
class LoadHomeDashboardUseCase {
  LoadHomeDashboardUseCase({
    required this._movements,
    required this._categories,
    required this._buildDashboard,
    required this._compareMonthExpenses,
  });

  final RemoteMovementRepository _movements;
  final CategoryRepository _categories;
  final BuildDashboardUseCase _buildDashboard;
  final CompareMonthExpensesUseCase _compareMonthExpenses;

  Future<HomeDashboard> call({required DateTime month}) async {
    final remoteMovements = await _movements.getAll();
    final remoteCategories = await _categories.getAll();

    final transactions = remoteMovements
        .map(_toFinanceTransaction)
        .toList(growable: false);
    final snapshot = _buildDashboard(transactions, month: month);
    final comparison = _compareMonthExpenses(
      current: snapshot.monthExpense,
      previous: snapshot.previousMonthExpense,
    );

    return HomeDashboard(
      snapshot: snapshot,
      comparison: comparison,
      categories: Map<String, Category>.unmodifiable(
        <String, Category>{
          for (final category in remoteCategories) category.id: category,
        },
      ),
      transactionCount: remoteMovements.length,
    );
  }

  static FinanceTransaction _toFinanceTransaction(RegisteredMovement movement) =>
      FinanceTransaction(
        type: movement.type == CategoryType.income
            ? FinanceTransactionType.income
            : FinanceTransactionType.expense,
        amount: movement.amount,
        categoryId: movement.categoryId,
        date: movement.date,
      );
}
