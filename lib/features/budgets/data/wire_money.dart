import 'package:agg/features/finance/domain/values/money.dart';

/// Convierte un importe `numeric(12,2)` recibido del servicio al [Money] exacto.
///
/// PostgREST puede entregar el número como texto o como número JSON; nunca se usa
/// aritmética de punto flotante para el valor guardado.
Money parseWireMoney(Object? value) {
  if (value is String) {
    return Money.parse(value);
  }
  if (value is num) {
    return Money.parse(value.toStringAsFixed(2));
  }
  throw FormatException('Importe ilegible en la fila remota.', value);
}
