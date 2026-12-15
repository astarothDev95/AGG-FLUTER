import 'package:agg/ui/agg_money_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatea centavos como dólares al estilo de EE. UU.', () {
    expect(formatCents(85050), r'$850.50');
    expect(formatCents(0), r'$0.00');
    expect(formatCents(123456), r'$1,234.56');
    expect(formatCents(-850), r'-$8.50');
  });

  test('agrega el signo explícito cuando la pantalla lo usa', () {
    expect(formatSignedCents(80000, isIncome: true), r'+ $800.00');
    expect(formatSignedCents(-850, isIncome: false), r'- $8.50');
  });

  test('enmascara todos los importes con la máscara compartida', () {
    expect(hiddenAmountMask, '••••');
    expect(formatCentsMasked(34250, visible: true), r'$342.50');
    expect(formatCentsMasked(34250, visible: false), '••••');
  });
}
