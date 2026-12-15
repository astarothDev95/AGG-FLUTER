import 'package:agg/features/finance/domain/values/money.dart';

import '../../domain/entities/savings_goal.dart';
import '../../domain/repositories/savings_goal_repository.dart';

/// Valida y guarda la meta de ahorro (S9).
class SaveSavingsGoalUseCase {
  const SaveSavingsGoalUseCase(this._repository);

  final SavingsGoalRepository _repository;

  Future<SavingsGoal> call({required String name, required Money target}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'El nombre no puede estar vacío.');
    }
    if (!target.isPositive) {
      throw ArgumentError.value(
        target,
        'target',
        'La meta debe ser mayor que cero.',
      );
    }
    return _repository.upsert(name: trimmed, target: target);
  }
}
