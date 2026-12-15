import '../../../../ui/agg_money_format.dart';

/// Importe con el signo de la app original: `"- $8.50"` si es negativo y
/// `"$8.50"` en caso contrario (S11).
String formatSignedBalanceCents(int cents) =>
    cents < 0 ? '- ${formatCents(cents.abs())}' : formatCents(cents);
