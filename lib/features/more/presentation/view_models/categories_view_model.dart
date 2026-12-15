import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/transactions/domain/use_cases/create_transaction_category_use_case.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../domain/models/delete_outcome.dart';
import '../values/more_messages.dart';
import 'more_status.dart';

export 'more_status.dart';

/// Estado y acciones de la administración de categorías (S11, S16).
class CategoriesViewModel extends ChangeNotifier {
  CategoriesViewModel({
    required this._categories,
    required this._createCategory,
  });

  final CategoryRepository _categories;
  final CreateTransactionCategoryUseCase _createCategory;

  MoreStatus _status = MoreStatus.loading;
  String? _errorMessage;
  List<Category> _all = const <Category>[];
  CategoryType _selectedType = CategoryType.expense;
  bool _isDisposed = false;

  MoreStatus get status => _status;
  bool get isLoading => _status == MoreStatus.loading;
  String? get errorMessage => _errorMessage;
  List<Category> get categories => _all;
  CategoryType get selectedType => _selectedType;

  List<Category> get visibleCategories => _all
      .where((category) => category.type == _selectedType)
      .toList(growable: false);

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
      final loaded = await _categories.getAll();
      if (_isDisposed) {
        return;
      }
      _all = List<Category>.unmodifiable(loaded);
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
      _errorMessage = MoreMessages.categoriesLoadError;
      _status = MoreStatus.error;
    }
    _notify();
  }

  void selectType(CategoryType type) {
    if (_selectedType == type) {
      return;
    }
    _selectedType = type;
    _notify();
  }

  Future<Category> createCategory({
    required String name,
    required CategoryType type,
    required CategoryIcon iconKey,
    required int colour,
  }) async {
    final created = await _createCategory(
      name: name,
      type: type,
      iconKey: iconKey,
      colour: colour,
    );
    if (!_isDisposed) {
      _all = List<Category>.unmodifiable(<Category>[..._all, created]);
      _status = MoreStatus.data;
      _notify();
    }
    return created;
  }

  Future<DeleteOutcome> deleteCategory(String id) async {
    Category? target;
    for (final category in _all) {
      if (category.id == id) {
        target = category;
        break;
      }
    }
    if (target == null) {
      return const DeleteOutcome(MoreDeleteResult.notFound);
    }
    if (target.isDefault) {
      return const DeleteOutcome(
        MoreDeleteResult.isDefault,
        message: MoreMessages.categoryIsDefault,
      );
    }
    try {
      await _categories.delete(id);
      if (!_isDisposed) {
        _all = List<Category>.unmodifiable(
          _all.where((category) => category.id != id),
        );
        if (_status != MoreStatus.error) {
          _status = _all.isEmpty ? MoreStatus.empty : MoreStatus.data;
        }
        _notify();
      }
      return const DeleteOutcome(
        MoreDeleteResult.deleted,
        message: MoreMessages.categoryDeleted,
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
        message: MoreMessages.categoryDeleteFallback,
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
