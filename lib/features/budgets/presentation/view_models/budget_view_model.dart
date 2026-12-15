import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/finance/domain/failures/invalid_money_exception.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/budget_page_data.dart';
import '../use_cases/load_budget_page_data_use_case.dart';
import '../use_cases/save_budget_limit_use_case.dart';
import '../use_cases/save_savings_goal_use_case.dart';
import 'budget_messages.dart';
import 'budget_status.dart';

export 'budget_status.dart';

/// Estado y acciones del presupuesto y la meta de ahorro (S9, S16).
class BudgetViewModel extends ChangeNotifier {
  BudgetViewModel({
    required this._loadUseCase,
    required this._saveBudgetUseCase,
    required this._saveGoalUseCase,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final LoadBudgetPageDataUseCase _loadUseCase;
  final SaveBudgetLimitUseCase _saveBudgetUseCase;
  final SaveSavingsGoalUseCase _saveGoalUseCase;
  final DateTime Function() _now;

  BudgetStatus _status = BudgetStatus.loading;
  String? _errorMessage;
  BudgetPageData? _data;
  bool _editingLimit = false;
  String? _editingCategoryId;
  String _limitDraft = '';
  String? _limitError;
  bool _savingLimit = false;
  bool _editingGoal = false;
  String _goalNameDraft = '';
  String _goalTargetDraft = '';
  String? _goalError;
  bool _savingGoal = false;
  bool _isDisposed = false;

  BudgetStatus get status => _status;
  bool get isLoading => _status == BudgetStatus.loading;
  String? get errorMessage => _errorMessage;
  BudgetPageData? get data => _data;
  bool get isEditingLimit => _editingLimit;
  String? get editingCategoryId => _editingCategoryId;
  String get limitDraft => _limitDraft;
  String? get limitError => _limitError;
  bool get isSavingLimit => _savingLimit;
  bool get isEditingGoal => _editingGoal;
  String get goalNameDraft => _goalNameDraft;
  String get goalTargetDraft => _goalTargetDraft;
  String? get goalError => _goalError;
  bool get isSavingGoal => _savingGoal;
  bool get isBusy => _savingLimit || _savingGoal;

  Future<void> load() async {
    _status = BudgetStatus.loading;
    _errorMessage = null;
    _data = null;
    _closeDialogs();
    _notify();
    await _fetch();
  }

  /// Recarga sin ocultar los datos visibles y sin cerrar el diálogo abierto.
  Future<void> refresh() async {
    if (_status == BudgetStatus.loading) {
      return;
    }
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      final data = await _loadUseCase(month: _now());
      if (_isDisposed) {
        return;
      }
      _data = data;
      _errorMessage = null;
      _status = data.hasConfiguration ? BudgetStatus.data : BudgetStatus.empty;
    } on RemoteFailure catch (failure) {
      if (_isDisposed) {
        return;
      }
      _errorMessage = failure.message;
      _status = BudgetStatus.error;
    } catch (_) {
      if (_isDisposed) {
        return;
      }
      _errorMessage = BudgetMessages.loadError;
      _status = BudgetStatus.error;
    }
    _notify();
  }

  bool beginEditLimit({String? categoryId}) {
    final data = _data;
    if (data == null ||
        isBusy ||
        _status == BudgetStatus.loading ||
        _status == BudgetStatus.error) {
      return false;
    }
    if (categoryId != null && !_isExpenseCategory(data, categoryId)) {
      return false;
    }
    _editingCategoryId = categoryId;
    _limitDraft = _limitFor(data, categoryId)?.format() ?? '';
    _limitError = null;
    _editingLimit = true;
    _editingGoal = false;
    _goalError = null;
    _notify();
    return true;
  }

  void selectBudgetCategory(String? categoryId) {
    final data = _data;
    if (data == null || !_editingLimit || isBusy) {
      return;
    }
    if (categoryId != null && !_isExpenseCategory(data, categoryId)) {
      return;
    }
    _editingCategoryId = categoryId;
    _limitDraft = _limitFor(data, categoryId)?.format() ?? '';
    _limitError = null;
    _notify();
  }

  void setLimitDraft(String value) {
    if (!_editingLimit || isBusy) {
      return;
    }
    _limitDraft = value;
    _limitError = null;
    _notify();
  }

  void dismissLimitEditor() {
    if (_savingLimit) {
      return;
    }
    _editingLimit = false;
    _editingCategoryId = null;
    _limitDraft = '';
    _limitError = null;
    _notify();
  }

  Future<bool> saveLimit() async {
    final data = _data;
    if (data == null || !_editingLimit || isBusy) {
      return false;
    }
    final Money parsed;
    try {
      parsed = Money.parse(_limitDraft);
    } on InvalidMoneyException {
      _limitError = BudgetMessages.validationError;
      _notify();
      return false;
    }
    final categoryId = _editingCategoryId;
    if (categoryId != null && !_isExpenseCategory(data, categoryId)) {
      _limitError = BudgetMessages.validationError;
      _notify();
      return false;
    }
    _savingLimit = true;
    _limitError = null;
    _notify();
    try {
      await _saveBudgetUseCase(categoryId: categoryId, limit: parsed);
      if (_isDisposed) {
        return true;
      }
      _savingLimit = false;
      _editingLimit = false;
      _editingCategoryId = null;
      _limitDraft = '';
      _limitError = null;
      await _fetch();
      return true;
    } catch (failure) {
      if (_isDisposed) {
        return false;
      }
      _savingLimit = false;
      _limitError = _saveFailure(BudgetMessages.saveError, failure);
      _notify();
      return false;
    }
  }

  bool beginEditGoal() {
    final data = _data;
    if (data == null ||
        isBusy ||
        _status == BudgetStatus.loading ||
        _status == BudgetStatus.error) {
      return false;
    }
    _goalNameDraft = data.goalName ?? '';
    _goalTargetDraft = data.goalProgress?.target.format() ?? '';
    _goalError = null;
    _editingGoal = true;
    _editingLimit = false;
    _limitError = null;
    _notify();
    return true;
  }

  void setGoalNameDraft(String value) {
    if (!_editingGoal || isBusy) {
      return;
    }
    _goalNameDraft = value;
    _goalError = null;
    _notify();
  }

  void setGoalTargetDraft(String value) {
    if (!_editingGoal || isBusy) {
      return;
    }
    _goalTargetDraft = value;
    _goalError = null;
    _notify();
  }

  void dismissGoalEditor() {
    if (_savingGoal) {
      return;
    }
    _editingGoal = false;
    _goalNameDraft = '';
    _goalTargetDraft = '';
    _goalError = null;
    _notify();
  }

  Future<bool> saveGoal() async {
    if (_data == null || !_editingGoal || isBusy) {
      return false;
    }
    final name = _goalNameDraft.trim();
    Money? target;
    if (name.isNotEmpty) {
      try {
        target = Money.parse(_goalTargetDraft);
      } on InvalidMoneyException {
        target = null;
      }
    }
    if (name.isEmpty || target == null) {
      _goalError = BudgetMessages.goalValidationError;
      _notify();
      return false;
    }
    _savingGoal = true;
    _goalError = null;
    _notify();
    try {
      await _saveGoalUseCase(name: name, target: target);
      if (_isDisposed) {
        return true;
      }
      _savingGoal = false;
      _editingGoal = false;
      _goalNameDraft = '';
      _goalTargetDraft = '';
      _goalError = null;
      await _fetch();
      return true;
    } catch (failure) {
      if (_isDisposed) {
        return false;
      }
      _savingGoal = false;
      _goalError = _saveFailure(BudgetMessages.goalSaveError, failure);
      _notify();
      return false;
    }
  }

  bool _isExpenseCategory(BudgetPageData data, String categoryId) =>
      data.expenseCategories.any((category) => category.id == categoryId);

  Money? _limitFor(BudgetPageData data, String? categoryId) {
    if (categoryId == null) {
      return data.generalLimit;
    }
    for (final item in data.categoryBudgets) {
      if (item.category.id == categoryId) {
        return item.limit;
      }
    }
    return null;
  }

  String _saveFailure(String fallback, Object failure) =>
      failure is RemoteFailure ? failure.message : fallback;

  void _closeDialogs() {
    _editingLimit = false;
    _editingCategoryId = null;
    _limitDraft = '';
    _limitError = null;
    _savingLimit = false;
    _editingGoal = false;
    _goalNameDraft = '';
    _goalTargetDraft = '';
    _goalError = null;
    _savingGoal = false;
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
