import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/categories/domain/category_ordering.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/failures/invalid_money_exception.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/values/calendar_date.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../domain/failures/transaction_form_load_exception.dart';
import '../../domain/models/saved_transaction.dart';
import '../../domain/use_cases/create_transaction_account_use_case.dart';
import '../../domain/use_cases/create_transaction_category_use_case.dart';
import '../../domain/use_cases/load_transaction_form_use_case.dart';
import '../../domain/use_cases/save_transaction_use_case.dart';
import 'transaction_form_messages.dart';
import 'transaction_form_status.dart';

export 'transaction_form_status.dart';

/// Estado y acciones del formulario de transacción (S7, S14, S15, S16).
class TransactionFormViewModel extends ChangeNotifier {
  TransactionFormViewModel({
    required this._loadUseCase,
    required this._saveUseCase,
    required this._createCategoryUseCase,
    required this._createAccountUseCase,
    this._movementId,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _date = CalendarDate.fromDateTime(_now());
  }

  final LoadTransactionFormUseCase _loadUseCase;
  final SaveTransactionUseCase _saveUseCase;
  final CreateTransactionCategoryUseCase _createCategoryUseCase;
  final CreateTransactionAccountUseCase _createAccountUseCase;
  final String? _movementId;
  final DateTime Function() _now;

  TransactionFormStatus _status = TransactionFormStatus.loading;
  String? _loadErrorMessage;
  String? _errorMessage;
  String? _categoryDialogError;
  String? _accountDialogError;
  List<Category> _categories = const <Category>[];
  List<Account> _accounts = const <Account>[];
  Map<String, int> _usageByCategoryId = const <String, int>{};
  CategoryType _type = CategoryType.expense;
  String _amount = '';
  String? _categoryId;
  String? _accountId;
  late DateTime _date;
  String _description = '';
  bool _isSaving = false;
  bool _isCreatingCategory = false;
  bool _isCreatingAccount = false;
  bool _isDisposed = false;
  RegisteredMovement? _existingMovement;
  SavedTransaction? _lastSaved;

  TransactionFormStatus get status => _status;
  String? get loadErrorMessage => _loadErrorMessage;
  String? get errorMessage => _errorMessage;
  String? get categoryDialogError => _categoryDialogError;
  String? get accountDialogError => _accountDialogError;
  List<Category> get categories => _categories;
  List<Account> get accounts => _accounts;
  Map<String, int> get usageByCategoryId => _usageByCategoryId;
  CategoryType get type => _type;
  String get amount => _amount;
  String? get categoryId => _categoryId;
  String? get accountId => _accountId;
  DateTime get date => _date;
  String get description => _description;
  bool get isSaving => _isSaving;
  bool get isCreatingCategory => _isCreatingCategory;
  bool get isCreatingAccount => _isCreatingAccount;
  SavedTransaction? get lastSaved => _lastSaved;
  bool get isBusy => _isSaving || _isCreatingCategory || _isCreatingAccount;
  bool get isEditing =>
      _movementId != null && _movementId.trim().isNotEmpty;

  List<Category> get orderedCategories => orderCategoriesByUsage(
        _categories.where((category) => category.type == _type).toList(),
        _usageByCategoryId,
      );

  List<Category> get quickCategories =>
      orderedCategories.take(4).toList(growable: false);

  Category? get selectedCategory => _findCategory(_categoryId);

  Category? _findCategory(String? id) {
    if (id == null) {
      return null;
    }
    for (final category in _categories) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  bool _matchesType(String? id, CategoryType type) {
    final category = _findCategory(id);
    return category != null && category.type == type;
  }

  bool get _canEdit => _status == TransactionFormStatus.data && !isBusy;

  Future<void> load() async {
    _status = TransactionFormStatus.loading;
    _loadErrorMessage = null;
    _errorMessage = null;
    _notify();
    try {
      final result = await _loadUseCase(
        movementId: isEditing ? _movementId!.trim() : null,
      );
      _categories = result.categories;
      _accounts = result.accounts;
      _usageByCategoryId = result.usageByCategoryId;
      final existing = result.existingMovement;
      _existingMovement = existing;
      _lastSaved = null;
      if (existing != null) {
        _type = existing.type;
        _amount = existing.amount.format();
        _categoryId = existing.categoryId;
        _accountId = existing.accountId;
        _date = CalendarDate.fromDateTime(existing.date);
        _description = existing.description ?? '';
      } else {
        _type = CategoryType.expense;
        _amount = '';
        _categoryId = null;
        _accountId = null;
        _date = CalendarDate.fromDateTime(_now());
        _description = '';
      }
      _status = TransactionFormStatus.data;
    } on TransactionFormLoadException catch (failure) {
      _loadErrorMessage = failure.message;
      _status = TransactionFormStatus.error;
    } on RemoteFailure catch (failure) {
      _loadErrorMessage = failure.message;
      _status = TransactionFormStatus.error;
    } catch (_) {
      _loadErrorMessage = TransactionFormMessages.loadFailure;
      _status = TransactionFormStatus.error;
    }
    _notify();
  }

  void setType(CategoryType value) {
    if (!_canEdit) {
      return;
    }
    _type = value;
    if (!_matchesType(_categoryId, value)) {
      _categoryId = null;
    }
    _errorMessage = null;
    _notify();
  }

  void clearCategoryDialogError() {
    if (_categoryDialogError == null) {
      return;
    }
    _categoryDialogError = null;
    _notify();
  }

  void clearAccountDialogError() {
    if (_accountDialogError == null) {
      return;
    }
    _accountDialogError = null;
    _notify();
  }

  void setAmount(String value) => _edit(() => _amount = value);
  void setDescription(String value) => _edit(() => _description = value);
  void setDate(DateTime value) =>
      _edit(() => _date = CalendarDate.fromDateTime(value));

  void setCategory(String? id) => _edit(() {
        _categoryId = _matchesType(id, _type) ? id : null;
      });

  void setAccount(String? id) => _edit(() {
        _accountId =
            id != null && _accounts.any((account) => account.id == id)
                ? id
                : null;
      });

  void _edit(void Function() apply) {
    if (!_canEdit) {
      return;
    }
    apply();
    _errorMessage = null;
    _notify();
  }

  Future<bool> save() async {
    if (!_canEdit) {
      return false;
    }
    final Money parsed;
    try {
      parsed = Money.parse(_amount);
    } on InvalidMoneyException {
      _errorMessage = Money.invalidMessage;
      _notify();
      return false;
    }
    final category = selectedCategory;
    if (category == null || category.type != _type) {
      _errorMessage = TransactionFormMessages.categoryError;
      _notify();
      return false;
    }
    if (_accountId == null ||
        !_accounts.any((account) => account.id == _accountId)) {
      _errorMessage = TransactionFormMessages.accountError;
      _notify();
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _lastSaved = null;
    _notify();
    try {
      final trimmed = _description.trim();
      final previous = isEditing ? _existingMovement : null;
      final savedMovement = await _saveUseCase(
        id: isEditing ? _movementId!.trim() : null,
        amount: parsed.format(),
        accountId: _accountId!,
        categoryId: category.id,
        type: _type,
        description: trimmed.isEmpty ? null : trimmed,
        date: CalendarDate.fromDateTime(_date),
      );
      _existingMovement = savedMovement;
      _lastSaved = SavedTransaction(
        movement: savedMovement,
        previous: previous,
      );
      _isSaving = false;
      _notify();
      return true;
    } catch (failure) {
      _isSaving = false;
      _errorMessage = _withRemote(TransactionFormMessages.saveFailure, failure);
      _notify();
      return false;
    }
  }

  Future<bool> createCategory({
    required String name,
    required CategoryIcon iconKey,
    required int colour,
  }) async {
    if (isBusy || _status != TransactionFormStatus.data) {
      return false;
    }
    _categoryDialogError = null;
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _categoryDialogError = TransactionFormMessages.categoryNameError;
      _notify();
      return false;
    }
    _isCreatingCategory = true;
    _notify();
    try {
      final created = await _createCategoryUseCase(
        name: trimmed,
        type: _type,
        iconKey: iconKey,
        colour: colour,
      );
      _categories = <Category>[..._categories, created];
      _categoryId = created.id;
      _errorMessage = null;
      _isCreatingCategory = false;
      _notify();
      return true;
    } catch (failure) {
      _isCreatingCategory = false;
      _categoryDialogError = _withRemote(
        TransactionFormMessages.categoryCreateFailure,
        failure,
      );
      _notify();
      return false;
    }
  }

  Future<bool> createAccount({required String name}) async {
    if (isBusy || _status != TransactionFormStatus.data) {
      return false;
    }
    _accountDialogError = null;
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _accountDialogError = TransactionFormMessages.accountNameError;
      _notify();
      return false;
    }
    _isCreatingAccount = true;
    _notify();
    try {
      final created = await _createAccountUseCase(name: trimmed);
      _accounts = <Account>[..._accounts, created];
      _accountId = created.id;
      _errorMessage = null;
      _isCreatingAccount = false;
      _notify();
      return true;
    } catch (failure) {
      _isCreatingAccount = false;
      _accountDialogError = _withRemote(
        TransactionFormMessages.accountCreateFailure,
        failure,
      );
      _notify();
      return false;
    }
  }

  static String _withRemote(String base, Object failure) {
    if (failure is RemoteFailure && failure.message.trim().isNotEmpty) {
      return '$base ${failure.message}';
    }
    return base;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }
}
