import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';

/// Datos remotos que necesita el formulario de transacción (S7, S14, S16).
class TransactionFormLoadResult {
  const TransactionFormLoadResult({
    required this.categories,
    required this.accounts,
    required this.usageByCategoryId,
    this.existingMovement,
  });

  final List<Category> categories;
  final List<Account> accounts;
  final Map<String, int> usageByCategoryId;
  final RegisteredMovement? existingMovement;
}
