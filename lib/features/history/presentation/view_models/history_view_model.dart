import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/values/calendar_date.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../domain/models/history_filter.dart';
import '../../domain/models/history_month_group.dart';
import '../../domain/models/history_pending_delete.dart';
import '../../domain/models/history_snapshot.dart';
import '../../domain/use_cases/delete_history_movement_use_case.dart';
import '../../domain/use_cases/load_history_use_case.dart';
import 'history_event.dart';
import 'history_messages.dart';
import 'history_status.dart';

export 'history_event.dart';
export 'history_status.dart';

/// Estado y acciones del historial remoto (S8, S13, S16).
class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel({
    required this._loadUseCase,
    required this._deleteUseCase,
    this._onDataChanged,
  });

  final LoadHistoryUseCase _loadUseCase;
  final DeleteHistoryMovementUseCase _deleteUseCase;
  final void Function()? _onDataChanged;
  final StreamController<HistoryEvent> _events =
      StreamController<HistoryEvent>.broadcast();

  HistoryStatus _status = HistoryStatus.loading;
  String? _errorMessage;
  List<RegisteredMovement> _movements = const <RegisteredMovement>[];
  List<Category> _categories = const <Category>[];
  List<Account> _accounts = const <Account>[];
  HistoryFilter _filter = const HistoryFilter();
  final Set<String> _hiddenIds = <String>{};
  String? _pendingDeleteId;
  int _tokenCounter = 0;
  int _pendingToken = 0;
  bool _isDisposed = false;

  HistoryStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<RegisteredMovement> get movements => _movements;
  List<Category> get categories => _categories;
  List<Account> get accounts => _accounts;
  HistoryFilter get filter => _filter;
  Stream<HistoryEvent> get events => _events.stream;

  bool get hasFilters => !_filter.isDefault;
  bool get isEmpty => visibleMovements.isEmpty;
  String get emptyMessage =>
      hasFilters ? HistoryMessages.emptyFiltered : HistoryMessages.emptyAll;

  HistoryPendingDelete? get pendingDelete {
    final id = _pendingDeleteId;
    if (id == null) {
      return null;
    }
    return HistoryPendingDelete(token: _pendingToken, movementId: id);
  }

  /// Movimientos visibles filtrados y ordenados por fecha descendente,
  /// conservando el orden remoto cuando dos filas comparten fecha.
  List<RegisteredMovement> get visibleMovements {
    final entries = <(int, RegisteredMovement)>[];
    for (var index = 0; index < _movements.length; index++) {
      final movement = _movements[index];
      if (_matches(movement)) {
        entries.add((index, movement));
      }
    }
    entries.sort((left, right) {
      final byDate = right.$2.date.compareTo(left.$2.date);
      if (byDate != 0) {
        return byDate;
      }
      return left.$1.compareTo(right.$1);
    });
    return entries.map((entry) => entry.$2).toList(growable: false);
  }

  /// Movimientos agrupados por mes calendario, del mes más reciente al más
  /// viejo y con las fechas más recientes primero dentro de cada mes (S8).
  List<HistoryMonthGroup> get months {
    final grouped = <int, List<RegisteredMovement>>{};
    for (final movement in visibleMovements) {
      final key = movement.date.year * 12 + (movement.date.month - 1);
      grouped.putIfAbsent(key, () => <RegisteredMovement>[]).add(movement);
    }
    final keys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return keys
        .map(
          (key) => HistoryMonthGroup(
            month: DateTime(key ~/ 12, key % 12 + 1),
            movements: List<RegisteredMovement>.unmodifiable(grouped[key]!),
          ),
        )
        .toList(growable: false);
  }

  Category? categoryFor(String id) {
    for (final category in _categories) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  Account? accountFor(String id) {
    for (final account in _accounts) {
      if (account.id == id) {
        return account;
      }
    }
    return null;
  }

  bool _matches(RegisteredMovement movement) {
    if (_hiddenIds.contains(movement.id)) {
      return false;
    }
    final filter = _filter;
    if (filter.type != null && movement.type != filter.type) {
      return false;
    }
    if (filter.categoryId != null && movement.categoryId != filter.categoryId) {
      return false;
    }
    if (filter.from != null && movement.date.isBefore(filter.from!)) {
      return false;
    }
    if (filter.to != null && movement.date.isAfter(filter.to!)) {
      return false;
    }
    return true;
  }

  Future<void> load() async {
    _status = HistoryStatus.loading;
    _errorMessage = null;
    _notify();
    await _fetch();
  }

  /// Recarga sin ocultar los datos que ya están en pantalla (S8).
  Future<void> refresh() async {
    if (_status == HistoryStatus.loading) {
      return;
    }
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      final snapshot = await _loadUseCase();
      if (_isDisposed) {
        return;
      }
      _applySnapshot(snapshot);
      _errorMessage = null;
      _status = HistoryStatus.data;
      _recomputeStatus();
    } on RemoteFailure catch (failure) {
      _errorMessage = failure.message;
      _status = HistoryStatus.error;
    } catch (_) {
      _errorMessage = HistoryMessages.loadError;
      _status = HistoryStatus.error;
    }
    _notify();
  }

  void _applySnapshot(HistorySnapshot snapshot) {
    _movements = List<RegisteredMovement>.unmodifiable(snapshot.movements);
    _categories = List<Category>.unmodifiable(snapshot.categories);
    _accounts = List<Account>.unmodifiable(snapshot.accounts);
  }

  void setType(CategoryType? type) {
    _filter = HistoryFilter(
      type: type,
      categoryId: _filter.categoryId,
      from: _filter.from,
      to: _filter.to,
    );
    _afterFilterChange();
  }

  void setCategory(String? id) {
    final selected = id != null && _categories.any((item) => item.id == id)
        ? id
        : null;
    _filter = HistoryFilter(
      type: _filter.type,
      categoryId: selected,
      from: _filter.from,
      to: _filter.to,
    );
    _afterFilterChange();
  }

  /// Valida y aplica el rango (ambos extremos obligatorios e inclusivos).
  bool setDateRange(DateTime? from, DateTime? to) {
    if (from == null && to == null) {
      _filter = HistoryFilter(
        type: _filter.type,
        categoryId: _filter.categoryId,
      );
      _afterFilterChange();
      return true;
    }
    if (from == null || to == null) {
      return false;
    }
    final start = CalendarDate.fromDateTime(from);
    final end = CalendarDate.fromDateTime(to);
    if (start.isAfter(end)) {
      _emit(const HistoryErrorMessage(HistoryMessages.dateRangeError));
      return false;
    }
    _filter = HistoryFilter(
      type: _filter.type,
      categoryId: _filter.categoryId,
      from: start,
      to: end,
    );
    _afterFilterChange();
    return true;
  }

  void clearFilters() {
    _filter = const HistoryFilter();
    _afterFilterChange();
  }

  void _afterFilterChange() {
    _recomputeStatus();
    _notify();
  }

  void _recomputeStatus() {
    if (_status == HistoryStatus.loading || _status == HistoryStatus.error) {
      return;
    }
    _status = visibleMovements.isEmpty
        ? HistoryStatus.empty
        : HistoryStatus.data;
  }

  /// Oculta la fila de inmediato y abre una eliminación diferida. Si ya había
  /// otra pendiente, la confirma en remoto antes de continuar (S8).
  Future<void> requestDelete(String id) async {
    if (_status == HistoryStatus.loading || _status == HistoryStatus.error) {
      return;
    }
    if (_hiddenIds.contains(id)) {
      return;
    }
    if (!_movements.any((movement) => movement.id == id)) {
      return;
    }
    final previous = _pendingDeleteId;
    _pendingDeleteId = id;
    _pendingToken = ++_tokenCounter;
    _hiddenIds.add(id);
    _recomputeStatus();
    _notify();
    if (previous != null) {
      await _commitDelete(previous);
    }
  }

  /// Resuelve el aviso: [undo] restaura sin escribir; confirmar borra en remoto.
  Future<bool> completeDelete(int token, {required bool undo}) async {
    final id = _pendingDeleteId;
    if (id == null || _pendingToken != token) {
      return false;
    }
    _pendingDeleteId = null;
    _pendingToken = 0;
    if (undo) {
      _hiddenIds.remove(id);
      _recomputeStatus();
      _notify();
      return false;
    }
    _notify();
    return _commitDelete(id);
  }

  Future<bool> _commitDelete(String id) async {
    try {
      await _deleteUseCase(id);
    } catch (_) {
      _hiddenIds.remove(id);
      if (!_isDisposed) {
        _recomputeStatus();
        _notify();
        _emit(const HistoryErrorMessage(HistoryMessages.deleteError));
      }
      return false;
    }
    _hiddenIds.remove(id);
    _movements = _movements
        .where((movement) => movement.id != id)
        .toList(growable: false);
    _onDataChanged?.call();
    if (!_isDisposed) {
      _recomputeStatus();
      _notify();
      await refresh();
    }
    return true;
  }

  void _emit(HistoryEvent event) {
    if (!_isDisposed && !_events.isClosed) {
      _events.add(event);
    }
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    final pending = _pendingDeleteId;
    _pendingDeleteId = null;
    _events.close();
    if (pending != null) {
      _hiddenIds.remove(pending);
      unawaited(
        _deleteUseCase(pending).then((_) {
          _onDataChanged?.call();
        }).catchError((Object _) {}),
      );
    }
    super.dispose();
  }
}
