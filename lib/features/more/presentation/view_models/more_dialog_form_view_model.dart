import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/transactions/presentation/view_models/transaction_form_messages.dart';
import 'package:agg/features/transactions/presentation/view_models/transaction_form_view_model.dart';

typedef CreateMoreCategory = Future<Category> Function({
  required String name,
  required CategoryType type,
  required CategoryIcon iconKey,
  required int colour,
});

typedef CreateMoreAccount = Future<Account> Function({required String name});

/// Adapta el ViewModel del formulario para reutilizar sus diálogos de alta
/// desde «Más» sin modificar la feature de transacciones (S7, S11, S14).
class MoreDialogFormViewModel extends TransactionFormViewModel {
  MoreDialogFormViewModel({
    required super.loadUseCase,
    required super.saveUseCase,
    required super.createCategoryUseCase,
    required super.createAccountUseCase,
    required this._categoryType,
    required this._onCreateCategory,
    required this._onCreateAccount,
  });

  final CategoryType _categoryType;
  final CreateMoreCategory _onCreateCategory;
  final CreateMoreAccount _onCreateAccount;

  bool _creatingCategory = false;
  String? _categoryDialogError;
  bool _creatingAccount = false;
  String? _accountDialogError;
  bool _dialogDisposed = false;

  @override
  bool get isCreatingCategory => _creatingCategory;

  @override
  String? get categoryDialogError => _categoryDialogError;

  @override
  bool get isCreatingAccount => _creatingAccount;

  @override
  String? get accountDialogError => _accountDialogError;

  @override
  void clearCategoryDialogError() {
    if (_categoryDialogError == null) {
      return;
    }
    _categoryDialogError = null;
    _notifyDialog();
  }

  @override
  void clearAccountDialogError() {
    if (_accountDialogError == null) {
      return;
    }
    _accountDialogError = null;
    _notifyDialog();
  }

  @override
  Future<bool> createCategory({
    required String name,
    required CategoryIcon iconKey,
    required int colour,
  }) async {
    if (_creatingCategory || _creatingAccount) {
      return false;
    }
    _categoryDialogError = null;
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _categoryDialogError = TransactionFormMessages.categoryNameError;
      _notifyDialog();
      return false;
    }
    _creatingCategory = true;
    _notifyDialog();
    try {
      await _onCreateCategory(
        name: trimmed,
        type: _categoryType,
        iconKey: iconKey,
        colour: colour,
      );
      _creatingCategory = false;
      _notifyDialog();
      return true;
    } catch (failure) {
      _creatingCategory = false;
      _categoryDialogError = _withRemote(
        TransactionFormMessages.categoryCreateFailure,
        failure,
      );
      _notifyDialog();
      return false;
    }
  }

  @override
  Future<bool> createAccount({required String name}) async {
    if (_creatingCategory || _creatingAccount) {
      return false;
    }
    _accountDialogError = null;
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _accountDialogError = TransactionFormMessages.accountNameError;
      _notifyDialog();
      return false;
    }
    _creatingAccount = true;
    _notifyDialog();
    try {
      await _onCreateAccount(name: trimmed);
      _creatingAccount = false;
      _notifyDialog();
      return true;
    } catch (failure) {
      _creatingAccount = false;
      _accountDialogError = _withRemote(
        TransactionFormMessages.accountCreateFailure,
        failure,
      );
      _notifyDialog();
      return false;
    }
  }

  static String _withRemote(String base, Object failure) {
    if (failure is RemoteFailure && failure.message.trim().isNotEmpty) {
      return '$base ${failure.message}';
    }
    return base;
  }

  void _notifyDialog() {
    if (!_dialogDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _dialogDisposed = true;
    super.dispose();
  }
}
