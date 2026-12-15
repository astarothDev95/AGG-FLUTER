import 'package:flutter/foundation.dart';

import 'package:agg/core/remote/remote_failure.dart';

import '../../domain/models/home_dashboard.dart';
import '../../domain/use_cases/load_home_dashboard_use_case.dart';

/// Estado del inicio (S16).
enum HomeStatus { loading, data, empty, error }

/// Estado del inicio con sus acciones (MVVM, S5, S6, S16).
///
/// No conoce el SDK ni el cliente remoto: sólo llama al caso de uso del inicio.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._loadDashboard, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  /// Mensaje para fallos no tipados del tablero.
  static const String defaultErrorMessage =
      'No se pudo cargar tu resumen financiero.';

  final LoadHomeDashboardUseCase _loadDashboard;
  final DateTime Function() _now;

  HomeStatus _status = HomeStatus.loading;
  HomeDashboard? _dashboard;
  String? _errorMessage;
  bool _amountsVisible = true;
  bool _isDisposed = false;

  HomeStatus get status => _status;

  bool get isLoading => _status == HomeStatus.loading;

  String? get errorMessage => _errorMessage;

  HomeDashboard? get dashboard => _dashboard;

  /// `true` mientras los importes no estén enmascarados.
  bool get amountsVisible => _amountsVisible;

  /// Lee el tablero remoto; conserva el estado de visibilidad de importes.
  Future<void> load() async {
    _status = HomeStatus.loading;
    _errorMessage = null;
    _dashboard = null;
    _notify();

    try {
      final dashboard = await _loadDashboard(month: _now());
      _dashboard = dashboard;
      _status = dashboard.hasMovements ? HomeStatus.data : HomeStatus.empty;
    } on RemoteFailure catch (failure) {
      _dashboard = null;
      _errorMessage = failure.message;
      _status = HomeStatus.error;
    } catch (_) {
      _dashboard = null;
      _errorMessage = defaultErrorMessage;
      _status = HomeStatus.error;
    }

    _notify();
  }

  /// Oculta o vuelve a mostrar todos los importes del inicio.
  void toggleAmountsVisibility() {
    _amountsVisible = !_amountsVisible;
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _notify() {
    if (_isDisposed) {
      return;
    }
    notifyListeners();
  }
}
