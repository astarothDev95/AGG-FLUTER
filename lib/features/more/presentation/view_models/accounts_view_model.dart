import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/accounts/domain/repositories/account_repository.dart';
import 'package:agg/features/transactions/domain/use_cases/create_transaction_account_use_case.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../domain/models/delete_outcome.dart';
import '../values/more_messages.dart';
import 'more_status.dart';

export 'more_status.dart';

/// Estado y acciones de la administración de cuentas (S14, S16).
class AccountsViewModel extends ChangeNotifier {
  AccountsViewModel({
    required this._accounts,
    required this._createAccount,
  });

  final AccountRepository _accounts;
  final CreateTransactionAccountUseCase _createAccount;

  MoreStatus _status = MoreStatus.loading;
  String? _errorMessage;
  List<Account> _all = const <Account>[];
  bool _isDisposed = false;

  MoreStatus get status => _status;
  bool get isLoading => _status == MoreStatus.loading;
  String? get errorMessage => _errorMessage;
  List<Account> get accounts => _all;

  Future<void> load() async {
    _status = MoreStatus.loading;
    _errorMessage = null;
    _notify();
    await _fetch();
  }

  /// Recarga sin ocultar la lista visible (pestaña reseleccionada o guardado).
  Future<void> refresh() async {
    if (_status == MoreStatus.loading) {
      return;
    }
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      final loaded = await _accounts.getAll();
      if (_isDisposed) {
        return;
      }
      _all = List<Account>.unmodifiable(loaded);
      _errorMessage = null;
      _status = _all.isEmpty ? MoreStatus.empty : MoreStatus.data;
    } on RemoteFailure catch (failure) {
      if (_isDisposed) {
        return;
      }
      _errorMessage = failure.message;
      _status = MoreStatus.error;
    } catch (_) {
      if (_isDisposed) {
        return;
      }
      _errorMessage = MoreMessages.accountsLoadError;
      _status = MoreStatus.error;
    }
    _notify();
  }

  Future<Account> createAccount({required String name}) async {
    final created = await _createAccount(name: name);
    if (!_isDisposed) {
      _all = List<Account>.unmodifiable(<Account>[..._all, created]);
      _status = MoreStatus.data;
      _notify();
    }
    return created;
  }

  Future<DeleteOutcome> deleteAccount(String id) async {
    if (!_all.any((account) => account.id == id)) {
      return const DeleteOutcome(MoreDeleteResult.notFound);
    }
    try {
      await _accounts.delete(id);
      if (!_isDisposed) {
        _all = List<Account>.unmodifiable(
          _all.where((account) => account.id != id),
        );
        if (_status != MoreStatus.error) {
          _status = _all.isEmpty ? MoreStatus.empty : MoreStatus.data;
        }
        _notify();
      }
      return const DeleteOutcome(
        MoreDeleteResult.deleted,
        message: MoreMessages.accountDeleted,
      );
    } on RemoteInUseFailure {
      return const DeleteOutcome(
        MoreDeleteResult.inUse,
        message: MoreMessages.categoryInUse,
      );
    } on RemoteFailure catch (failure) {
      return DeleteOutcome(
        MoreDeleteResult.failed,
        message: failure.message,
        canRetry: failure.canRetry,
      );
    } catch (_) {
      return const DeleteOutcome(
        MoreDeleteResult.failed,
        message: MoreMessages.accountDeleteFallback,
        canRetry: true,
      );
    }
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
