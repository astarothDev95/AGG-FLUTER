import 'package:agg/features/finance/domain/values/percent_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('roundedDivision', () {
    test('redondea medios hacia infinito positivo', () {
      expect(roundedDivision(5, 2), 3);
      expect(roundedDivision(-5, 2), -2);
      expect(roundedDivision(1, 2), 1);
      expect(roundedDivision(-1, 2), 0);
      expect(roundedDivision(27, 2), 14);
      expect(roundedDivision(-27, 2), -13);
      expect(roundedDivision(-25, 2), -12);
      expect(roundedDivision(3, 2), 2);
      expect(roundedDivision(-3, 2), -1);
    });

    test('redondea valores no medios al entero más cercano', () {
      expect(roundedDivision(49, 10), 5);
      expect(roundedDivision(-49, 10), -5);
      expect(roundedDivision(51, 10), 5);
      expect(roundedDivision(-51, 10), -5);
      expect(roundedDivision(26, 10), 3);
      expect(roundedDivision(-26, 10), -3);
      expect(roundedDivision(24, 10), 2);
      expect(roundedDivision(-24, 10), -2);
    });

    test('normaliza denominador negativo hacia infinito positivo', () {
      expect(roundedDivision(-5, -2), 3);
      expect(roundedDivision(5, -2), -2);
      expect(roundedDivision(1, -2), 0);
    });

    test('rechaza denominador cero', () {
      expect(() => roundedDivision(1, 0), throwsArgumentError);
    });
  });

  group('roundedSharePercent', () {
    test('comparte con medios positivos hacia arriba y total cero en cero', () {
      expect(roundedSharePercent(100, 800), 13);
      expect(roundedSharePercent(700, 800), 88);
      expect(roundedSharePercent(1, 200), 1);
      expect(roundedSharePercent(100, 0), 0);
    });
  });
}
