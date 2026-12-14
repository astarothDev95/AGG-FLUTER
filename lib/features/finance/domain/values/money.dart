import '../failures/invalid_money_exception.dart';

/// Importe exacto guardado en centavos enteros (S15).
///
/// El texto decimal que escribe el usuario o que llega del servicio se convierte
/// una sola vez acá; nunca pasa por `double`. El máximo aceptado al parsear es
/// el de `numeric(12,2)`: `9999999999.99`.
class Money implements Comparable<Money> {
  const Money.fromCents(this.cents);

  /// Mayor valor representable en `numeric(12,2)`, en centavos.
  static const int maxCents = 999999999999;

  /// Mensaje único para cualquier entrada rechazada por [parse] (S7).
  static const String invalidMessage =
      'Ingresá un monto mayor que cero con hasta dos decimales.';

  /// Parte entera y, opcionalmente, hasta dos decimales con coma o punto.
  static final RegExp _shape = RegExp(r'^[0-9]+(?:[.,][0-9]{1,2})?$');

  /// Cantidad exacta en centavos.
  final int cents;

  /// Convierte texto decimal positivo en un [Money] exacto.
  ///
  /// Acepta «123,45» y «123.45», sin separador de miles. Rechaza más de dos
  /// decimales, cero, negativos, texto no numérico y montos que no caben en
  /// `numeric(12,2)`.
  static Money parse(String raw) {
    final value = raw.trim();
    if (!_shape.hasMatch(value)) {
      throw const InvalidMoneyException(invalidMessage);
    }
    final separator = value.contains(',') ? ',' : '.';
    final parts = value.split(separator);
    final wholeText = parts[0].replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final whole = int.tryParse(wholeText);
    if (whole == null || whole > maxCents ~/ 100) {
      throw const InvalidMoneyException(invalidMessage);
    }
    final fractionText = parts.length == 2 ? parts[1] : '';
    final fraction =
        fractionText.isEmpty ? 0 : int.parse(fractionText.padRight(2, '0'));
    final total = whole * 100 + fraction;
    if (total <= 0 || total > maxCents) {
      throw const InvalidMoneyException(invalidMessage);
    }
    return Money.fromCents(total);
  }

  /// Texto decimal con exactamente dos decimales, sin separador de miles.
  String format() {
    final sign = cents < 0 ? '-' : '';
    final absolute = cents.abs();
    final whole = absolute ~/ 100;
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    return '$sign$whole.$fraction';
  }

  /// `true` si el importe es mayor que cero.
  bool get isPositive => cents > 0;

  /// `true` si el importe es exactamente cero.
  bool get isZero => cents == 0;

  /// `true` si el importe es menor que cero.
  bool get isNegative => cents < 0;

  Money operator +(Money other) => Money.fromCents(cents + other.cents);

  Money operator -(Money other) => Money.fromCents(cents - other.cents);

  Money operator -() => Money.fromCents(-cents);

  bool operator <(Money other) => cents < other.cents;

  bool operator <=(Money other) => cents <= other.cents;

  bool operator >(Money other) => cents > other.cents;

  bool operator >=(Money other) => cents >= other.cents;

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Money && other.cents == cents;

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() => format();
}
