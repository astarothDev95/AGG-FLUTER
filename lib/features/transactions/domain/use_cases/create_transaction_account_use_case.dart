import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/accounts/domain/repositories/account_repository.dart';

/// Crea una cuenta remota del usuario autenticado (S14).
class CreateTransactionAccountUseCase {
  const CreateTransactionAccountUseCase(this._repository);

  final AccountRepository _repository;

  Future<Account> call({required String name}) =>
      _repository.create(name: name);
}
