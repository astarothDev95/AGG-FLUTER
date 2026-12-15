import 'package:agg/features/accounts/domain/repositories/account_repository.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';

import '../failures/transaction_form_load_exception.dart';
import '../models/transaction_form_load_result.dart';

/// Carga categorías, cuentas, uso y el movimiento en edición desde el servicio
/// remoto (S7, S14, S16).
class LoadTransactionFormUseCase {
  const LoadTransactionFormUseCase({
    required this._categories,
    required this._accounts,
    required this._movements,
  });

  final CategoryRepository _categories;
  final AccountRepository _accounts;
  final RemoteMovementRepository _movements;

  Future<TransactionFormLoadResult> call({String? movementId}) async {
    final remoteCategories = await _categories.getAll();
    final remoteAccounts = await _accounts.getAll();
    final remoteMovements = await _movements.getAll();

    final normalizedId = movementId?.trim();
    RegisteredMovement? existing;
    if (normalizedId != null && normalizedId.isNotEmpty) {
      for (final movement in remoteMovements) {
        if (movement.id == normalizedId) {
          existing = movement;
          break;
        }
      }
      if (existing == null) {
        throw const TransactionFormLoadException(
          'La transacción ya no existe.',
        );
      }
    }

    final usageByCategoryId = <String, int>{};
    for (final movement in remoteMovements) {
      usageByCategoryId[movement.categoryId] =
          (usageByCategoryId[movement.categoryId] ?? 0) + 1;
    }

    return TransactionFormLoadResult(
      categories: List.unmodifiable(remoteCategories),
      accounts: List.unmodifiable(remoteAccounts),
      usageByCategoryId: Map.unmodifiable(usageByCategoryId),
      existingMovement: existing,
    );
  }
}
