import 'package:agg/features/accounts/domain/repositories/account_repository.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/movements/domain/use_cases/get_remote_movements_use_case.dart';

import '../models/history_snapshot.dart';

/// Consulta los movimientos, categorías y cuentas remotos del historial (S8).
class LoadHistoryUseCase {
  LoadHistoryUseCase({
    required this._movements,
    required this._categories,
    required this._accounts,
  });

  final GetRemoteMovementsUseCase _movements;
  final CategoryRepository _categories;
  final AccountRepository _accounts;

  Future<HistorySnapshot> call() async {
    final movements = await _movements();
    final categories = await _categories.getAll();
    final accounts = await _accounts.getAll();
    return HistorySnapshot(
      movements: movements,
      categories: categories,
      accounts: accounts,
    );
  }
}
