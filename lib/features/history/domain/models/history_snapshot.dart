import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';

/// Datos remotos que alimentan el historial (S8, S16).
class HistorySnapshot {
  const HistorySnapshot({
    required this.movements,
    required this.categories,
    required this.accounts,
  });

  final List<RegisteredMovement> movements;
  final List<Category> categories;
  final List<Account> accounts;
}
