import 'package:flutter/foundation.dart';

import '../../domain/failures/invalid_movement_exception.dart';
import '../../domain/use_cases/register_movement_use_case.dart';

/// Estado del formulario de registro (MVVM).
class RegisterMovementViewModel extends ChangeNotifier {
  RegisterMovementViewModel(this._registerMovement);

  static const String _invalidAmountMessage = 'Ingresá un monto válido.';
  static const String _ambiguousAmountMessage =
      'Ingresá el monto con hasta dos decimales y sin separador de miles, '
      'por ejemplo 123,45.';

  /// Monto con hasta dos decimales; admite coma o punto como separador.
  static final RegExp _amountShape = RegExp(r'^[+-]?\d+([.,]\d{1,2})?$');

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
    final rawAmount = amount.trim();
    final parsedAmount = _parseAmount(rawAmount);
    if (parsedAmount == null) {
      _errorMessage = _isAmbiguousAmount(rawAmount)
          ? _ambiguousAmountMessage
          : _invalidAmountMessage;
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

  static double? _parseAmount(String value) {
    if (!_amountShape.hasMatch(value)) {
      return null;
    }
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite) {
      return null;
    }
    return parsed;
  }

  /// Separa una entrada con forma numérica que no cabe en dos decimales
  /// (1.500, 0,001, 1.500,50, 1.500.000) de un texto que no es un monto.
  static bool _isAmbiguousAmount(String value) {
    if (!RegExp(r'^[+-]?[\d.,]+$').hasMatch(value)) {
      return false;
    }
    if (value.contains(',') && value.contains('.')) {
      return true;
    }
    final fraction = RegExp(r'[.,](\d+)$').firstMatch(value)?.group(1);
    return fraction != null && fraction.length > 2;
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
