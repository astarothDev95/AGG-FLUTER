/// Aritmética entera para porcentajes y proporciones (S15).
///
/// No usa `double`: replica `Math.round`/`roundToInt` de Kotlin, es decir
/// `floor(x + 0.5)`. Los empates se redondean hacia infinito positivo:
/// `12.5 -> 13`, `-12.5 -> -12`, `-13.5 -> -13`, `-0.5 -> 0`.
int roundedDivision(int numerator, int denominator) {
  if (denominator == 0) {
    throw ArgumentError.value(denominator, 'denominator', 'No puede ser cero');
  }
  var n = numerator;
  var d = denominator;
  if (d < 0) {
    n = -n;
    d = -d;
  }
  var quotient = n ~/ d;
  var remainder = n - quotient * d;
  if (remainder < 0) {
    quotient -= 1;
    remainder += d;
  }
  return remainder * 2 >= d ? quotient + 1 : quotient;
}

/// Porcentaje redondeado de [amount] sobre [total]; cero si no hay total.
int roundedSharePercent(int amount, int total) {
  if (total <= 0) {
    return 0;
  }
  return roundedDivision(amount * 100, total);
}
