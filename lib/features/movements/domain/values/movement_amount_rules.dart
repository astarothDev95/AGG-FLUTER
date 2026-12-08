import '../failures/invalid_movement_exception.dart';

/// Reglas del importe de un movimiento: la forma del texto que escribe el usuario
/// y el rango del valor.
///
/// Viven en `domain` porque las usan dos caminos: el caso de uso local
/// (`RegisterMovementUseCase`) y el remoto (`RegisterRemoteMovementUseCase`). Cada
/// problema tiene un mensaje propio para que la interfaz pueda distinguirlos.
abstract final class MovementAmountRules {
  /// Texto que no es un monto.
  static const String invalidMessage = 'Ingresá un monto válido.';

  /// Texto numérico que no cabe en dos decimales o que mezcla separadores.
  static const String ambiguousMessage =
      'Ingresá el monto con hasta dos decimales y sin separador de miles, '
      'por ejemplo 123,45.';

  /// Monto que no es un número finito mayor a cero.
  static const String notPositiveMessage = 'El monto debe ser mayor a cero.';

  /// Monto con hasta dos decimales; admite coma o punto como separador.
  static final RegExp _shape = RegExp(r'^[+-]?\d+([.,]\d{1,2})?$');

  /// Texto compuesto solo por dígitos y separadores decimales.
  static final RegExp _numericShape = RegExp(r'^[+-]?[\d.,]+$');

  /// Convierte el texto del usuario en un importe válido.
  ///
  /// Lanza [InvalidMovementException] con el mensaje que corresponde al problema:
  /// [ambiguousMessage] si la forma no cabe en dos decimales, [invalidMessage] si
  /// no es un número, y [notPositiveMessage] si el valor no es mayor a cero.
  static double parse(String raw) {
    final value = raw.trim();
    if (!_shape.hasMatch(value)) {
      throw InvalidMovementException(
        _isAmbiguous(value) ? ambiguousMessage : invalidMessage,
      );
    }
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null) {
      throw const InvalidMovementException(invalidMessage);
    }
    return requirePositive(parsed);
  }

  /// Exige que [amount] sea un número finito mayor a cero y lo devuelve.
  static double requirePositive(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw const InvalidMovementException(notPositiveMessage);
    }
    return amount;
  }

  /// Separa una entrada con forma numérica que no cabe en dos decimales
  /// (1.500, 0,001, 1.500,50, 1.500.000) de un texto que no es un monto.
  static bool _isAmbiguous(String value) {
    if (!_numericShape.hasMatch(value)) {
      return false;
    }
    if (value.contains(',') && value.contains('.')) {
      return true;
    }
    final fraction = RegExp(r'[.,](\d+)$').firstMatch(value)?.group(1);
    return fraction != null && fraction.length > 2;
  }
}
