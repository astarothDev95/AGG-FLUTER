import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/more/domain/models/delete_outcome.dart';
import 'package:agg/features/more/presentation/view_models/accounts_view_model.dart';
import 'package:agg/features/transactions/domain/use_cases/create_transaction_account_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/more_fakes.dart';

const Account _cash = Account(id: 'a1', name: 'Efectivo');
const Account _savings = Account(id: 'a2', name: 'Caja de ahorro');

AccountsViewModel _viewModel(FakeMoreAccountRepository repository) =>
    AccountsViewModel(
      accounts: repository,
      createAccount: CreateTransactionAccountUseCase(repository),
    );

void main() {
  test('carga con estado de carga y luego datos', () async {
    final gate = Completer<void>();
    final repository = FakeMoreAccountRepository()
      ..getAllGate = gate
      ..accounts.addAll(<Account>[_cash]);
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);

    expect(viewModel.status, MoreStatus.loading);
    final pending = viewModel.load();
    expect(viewModel.status, MoreStatus.loading);
    gate.complete();
    await pending;

    expect(viewModel.status, MoreStatus.data);
    expect(viewModel.accounts, <Account>[_cash]);
  });

  test('sin cuentas queda en estado vacío', () async {
    final viewModel = _viewModel(FakeMoreAccountRepository());
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, MoreStatus.empty);
    expect(viewModel.accounts, isEmpty);
  });

  test('error de carga muestra el mensaje remoto y el reintento recupera',
      () async {
    final repository = FakeMoreAccountRepository()
      ..getAllFailures.add(const RemoteFailure(RemoteFailure.unreachableMessage))
      ..accounts.add(_cash);
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, MoreStatus.error);
    expect(viewModel.errorMessage, RemoteFailure.unreachableMessage);

    await viewModel.load();
    expect(viewModel.status, MoreStatus.data);
    expect(repository.getAllCalls, 2);
  });

  test('crea una cuenta y la agrega a la lista', () async {
    final repository = FakeMoreAccountRepository()..accounts.add(_cash);
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final created = await viewModel.createAccount(name: 'Tarjeta');

    expect(created.name, 'Tarjeta');
    expect(repository.createNames, <String>['Tarjeta']);
    expect(viewModel.accounts.map((account) => account.name), contains('Tarjeta'));
    expect(viewModel.status, MoreStatus.data);
  });

  test('elimina una cuenta e informa cuenta eliminada', () async {
    final repository =
        FakeMoreAccountRepository()..accounts.addAll(<Account>[_cash, _savings]);
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final outcome = await viewModel.deleteAccount('a2');

    expect(outcome.result, MoreDeleteResult.deleted);
    expect(outcome.message, 'Cuenta eliminada');
    expect(outcome.canRetry, isFalse);
    expect(repository.deleteCalls, <String>['a2']);
    expect(viewModel.accounts, <Account>[_cash]);
  });

  test('una cuenta en uso conserva su mensaje exacto sin reintento',
      () async {
    final repository = FakeMoreAccountRepository()
      ..accounts.add(_cash)
      ..deleteFailures.add(const RemoteInUseFailure());
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final outcome = await viewModel.deleteAccount('a1');

    expect(outcome.result, MoreDeleteResult.inUse);
    expect(
      outcome.message,
      'No se puede eliminar: tiene transacciones registradas.',
    );
    expect(outcome.canRetry, isFalse);
    expect(viewModel.accounts, hasLength(1));
  });

  test('un fallo remoto muestra el mensaje tipado y permite reintentar',
      () async {
    final repository = FakeMoreAccountRepository()
      ..accounts.add(_cash)
      ..deleteFailures.add(
        const RemoteFailure(RemoteFailure.unreachableMessage, canRetry: true),
      );
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final failed = await viewModel.deleteAccount('a1');
    expect(failed.result, MoreDeleteResult.failed);
    expect(failed.message, RemoteFailure.unreachableMessage);
    expect(failed.canRetry, isTrue);

    final retried = await viewModel.deleteAccount('a1');
    expect(retried.result, MoreDeleteResult.deleted);
  });
}
