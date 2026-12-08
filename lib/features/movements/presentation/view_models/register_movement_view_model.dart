import 'package:flutter/foundation.dart';

import '../../domain/failures/invalid_movement_exception.dart';
import '../../domain/use_cases/register_movement_use_case.dart';

/// Estado del formulario de registro (MVVM).
class RegisterMovementViewModel extends ChangeNotifier {
  RegisterMovementViewModel(this._registerMovement);

  final RegisterMovementUseCase _registerMovement;

  bool _isSaving = false;
  String? _errorMessage;
  bool _isDisposed = false;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  Future<bool> save({
    required String amount,
    required String account,
    required String category,
  }) async {
    final parsedAmount = double.tryParse(amount.trim().replaceAll(',', '.'));
    if (parsedAmount == null || !parsedAmount.isFinite) {
      _errorMessage = 'Ingresá un monto válido.';
      _notify();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    _notify();

    try {
      await _registerMovement(
        amount: parsedAmount,
        account: account,
        category: category,
      );
      return true;
    } on InvalidMovementException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo guardar el movimiento.';
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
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
