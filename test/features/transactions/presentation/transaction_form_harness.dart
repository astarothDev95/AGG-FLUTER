import 'package:agg/features/movements/domain/use_cases/register_remote_movement_use_case.dart';
import 'package:agg/features/movements/domain/use_cases/update_remote_movement_use_case.dart';
import 'package:agg/features/transactions/domain/use_cases/create_transaction_account_use_case.dart';
import 'package:agg/features/transactions/domain/use_cases/create_transaction_category_use_case.dart';
import 'package:agg/features/transactions/domain/use_cases/load_transaction_form_use_case.dart';
import 'package:agg/features/transactions/domain/use_cases/save_transaction_use_case.dart';
import 'package:agg/features/transactions/presentation/view_models/transaction_form_view_model.dart';

import '../doubles/transaction_doubles.dart';

/// Arma el ViewModel sobre dobles escritos a mano, sin red (S17).
class TransactionFormHarness {
  final FakeTransactionCategoryRepository categories =
      FakeTransactionCategoryRepository();
  final FakeTransactionAccountRepository accounts =
      FakeTransactionAccountRepository();
  final FakeTransactionMovementRepository movements =
      FakeTransactionMovementRepository();

  late final LoadTransactionFormUseCase loadUseCase = LoadTransactionFormUseCase(
    categories: categories,
    accounts: accounts,
    movements: movements,
  );
  late final SaveTransactionUseCase saveUseCase = SaveTransactionUseCase(
    register: RegisterRemoteMovementUseCase(movements),
    update: UpdateRemoteMovementUseCase(movements),
  );
  late final CreateTransactionCategoryUseCase createCategoryUseCase =
      CreateTransactionCategoryUseCase(categories);
  late final CreateTransactionAccountUseCase createAccountUseCase =
      CreateTransactionAccountUseCase(accounts);

  TransactionFormViewModel buildViewModel({
    String? movementId,
    DateTime Function()? now,
  }) =>
      TransactionFormViewModel(
        loadUseCase: loadUseCase,
        saveUseCase: saveUseCase,
        createCategoryUseCase: createCategoryUseCase,
        createAccountUseCase: createAccountUseCase,
        movementId: movementId,
        now: now,
      );
}
