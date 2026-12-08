import 'package:flutter/foundation.dart';

import '../../domain/entities/movement.dart';
import '../../domain/use_cases/get_movements_use_case.dart';

/// Estado de la consulta de movimientos (MVVM).
class MovementsViewModel extends ChangeNotifier {
  MovementsViewModel(this._getMovements);

  final GetMovementsUseCase _getMovements;

  List<Movement> _movements = const <Movement>[];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  List<Movement> get movements => _movements;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      _movements = await _getMovements();
    } catch (_) {
      _errorMessage = 'No se pudieron leer los movimientos guardados.';
    }

    _isLoading = false;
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
