import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/use_cases/compare_month_expenses_use_case.dart';
import 'package:agg/features/finance/domain/use_cases/get_monthly_summary_use_case.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/use_cases/get_remote_movements_use_case.dart';

import '../models/monthly_summary_page_data.dart';

/// Lee los movimientos y las categorías remotas y arma el resumen mensual con
/// los casos de uso puros del dominio (S11, S13).
class LoadMonthlySummaryUseCase {
  LoadMonthlySummaryUseCase({
    required this._movements,
    required this._categories,
    required this._getMonthlySummary,
    required this._compareMonthExpenses,
  });

  final GetRemoteMovementsUseCase _movements;
  final CategoryRepository _categories;
  final GetMonthlySummaryUseCase _getMonthlySummary;
  final CompareMonthExpensesUseCase _compareMonthExpenses;

  Future<MonthlySummaryPageData> call({required DateTime month}) async {
    final remoteMovements = await _movements();
    final remoteCategories = await _categories.getAll();

    final transactions = remoteMovements
        .map(_toFinanceTransaction)
        .toList(growable: false);
    final summary = _getMonthlySummary(transactions, month: month);
    final comparison = _compareMonthExpenses(
      current: summary.expense,
      previous: summary.previousExpense,
    );

    return MonthlySummaryPageData(
      summary: summary,
      comparison: comparison,
      categories: Map<String, Category>.unmodifiable(<String, Category>{
        for (final category in remoteCategories) category.id: category,
      }),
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
