/// Formato de dinero de la app original (S6, S15): dólares al estilo de
/// EE. UU. sobre centavos enteros, sin pasar por punto flotante.
String formatCents(int cents) {
  final negative = cents < 0;
  final absolute = cents.abs();
  final whole = absolute ~/ 100;
  final fraction = (absolute % 100).toString().padLeft(2, '0');
  final grouped = whole.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );
  return '${negative ? '-' : ''}\$$grouped.$fraction';
}

/// Igual que [formatCents] con el signo explícito de la app original:
/// `"+ $800.00"` para ingresos y `"- $8.50"` para egresos.
String formatSignedCents(int cents, {required bool isIncome}) =>
    '${isIncome ? '+' : '-'} ${formatCents(cents.abs())}';

/// Máscara compartida del inicio cuando los importes están ocultos (S6).
const String hiddenAmountMask = '••••';

/// Formatea [cents] o devuelve la máscara cuando [visible] es `false`.
String formatCentsMasked(int cents, {required bool visible}) =>
    visible ? formatCents(cents) : hiddenAmountMask;
