import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../domain/models/monthly_summary_page_data.dart';
import '../../domain/use_cases/load_monthly_summary_use_case.dart';
import '../values/more_messages.dart';
import 'more_status.dart';

export 'more_status.dart';

/// Estado y navegación del resumen mensual (S11, S16).
class MonthlySummaryViewModel extends ChangeNotifier {
  MonthlySummaryViewModel({
    required this._loadUseCase,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _month = _firstOfMonth(_now());
  }

  final LoadMonthlySummaryUseCase _loadUseCase;
  final DateTime Function() _now;

  late DateTime _month;
  MoreStatus _status = MoreStatus.loading;
  String? _errorMessage;
  MonthlySummaryPageData? _data;
  bool _isDisposed = false;

  MoreStatus get status => _status;
  bool get isLoading => _status == MoreStatus.loading;
  String? get errorMessage => _errorMessage;
  MonthlySummaryPageData? get data => _data;
  DateTime get month => _month;
  bool get canGoNext => _isBeforeMonth(_month, _firstOfMonth(_now()));

  Future<void> load() async {
    _status = MoreStatus.loading;
    _errorMessage = null;
    _data = null;
    _notify();
    await _fetch();
  }

  /// Recarga sin ocultar los datos visibles (señal compartida del router).
  Future<void> refresh() async {
    if (_status == MoreStatus.loading) {
      return;
    }
    await _fetch();
  }

  Future<void> showPreviousMonth() async {
    _month = DateTime(_month.year, _month.month - 1, 1);
    await _loadSelectedMonth();
  }

  Future<void> showNextMonth() async {
    if (!canGoNext) {
      return;
    }
    _month = DateTime(_month.year, _month.month + 1, 1);
    await _loadSelectedMonth();
  }

  Future<void> _loadSelectedMonth() async {
    _status = MoreStatus.loading;
    _errorMessage = null;
    _notify();
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      final data = await _loadUseCase(month: _month);
      if (_isDisposed) {
        return;
      }
      _data = data;
      _errorMessage = null;
      _status = data.isEmptyMonth ? MoreStatus.empty : MoreStatus.data;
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
      _errorMessage = MoreMessages.summaryLoadError;
      _status = MoreStatus.error;
    }
    _notify();
  }

  static DateTime _firstOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static bool _isBeforeMonth(DateTime left, DateTime right) =>
      left.year < right.year ||
      (left.year == right.year && left.month < right.month);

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
