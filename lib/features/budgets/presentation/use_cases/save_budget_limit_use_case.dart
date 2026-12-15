import 'package:agg/features/finance/domain/values/money.dart';

import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';

/// Valida y guarda un límite general o de categoría sin duplicados (S9).
class SaveBudgetLimitUseCase {
  const SaveBudgetLimitUseCase(this._repository);

  final BudgetRepository _repository;

  Future<Budget> call({String? categoryId, required Money limit}) {
    if (!limit.isPositive) {
      throw ArgumentError.value(
        limit,
        'limit',
        'El límite debe ser mayor que cero.',
      );
    }
    return _repository.upsert(categoryId: categoryId, limit: limit);
  }
}
