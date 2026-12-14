import 'package:agg/features/finance/domain/failures/invalid_money_exception.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _invalidMoney() => throwsA(
      isA<InvalidMoneyException>().having(
        (error) => error.message,
        'message',
        'Ingresá un monto mayor que cero con hasta dos decimales.',
      ),
    );

void main() {
  group('Money.parse', () {
    test('acepta coma o punto y conserva los centavos exactos', () {
      expect(Money.parse('123,45').cents, 12345);
      expect(Money.parse('123.45').cents, 12345);
      expect(Money.parse('8').cents, 800);
      expect(Money.parse('8.5').cents, 850);
      expect(Money.parse('8,05').cents, 805);
      expect(Money.parse('0.01').cents, 1);
      expect(Money.parse(' 8,50 ').cents, 850);
      expect(Money.parse('0008.50').cents, 850);
    });

    test('acepta el máximo exacto de numeric(12,2)', () {
      expect(Money.parse('9999999999.99').cents, Money.maxCents);
      expect(Money.maxCents, 999999999999);
    });

    test('rechaza vacío, no numérico, más de dos decimales y separadores mezclados',
        () {
      const invalid = <String>[
        '',
        '   ',
        'abc',
        '1e3',
        'NaN',
        'Infinity',
        '1,2.3',
        '1.234',
        '1,234',
        '1.',
        ',5',
        '.5',
        '1 234',
        '1,25,3',
        '+1',
      ];
      for (final text in invalid) {
        expect(() => Money.parse(text), _invalidMoney(), reason: text);
      }
    });

    test('rechaza cero y negativos', () {
      for (final text in <String>['0', '0.00', '0,0', '-0.01', '-1']) {
        expect(() => Money.parse(text), _invalidMoney(), reason: text);
      }
    });

    test('rechaza montos por encima de numeric(12,2)', () {
      for (final text in <String>[
        '10000000000',
        '10000000000.00',
        '999999999999999999999',
      ]) {
        expect(() => Money.parse(text), _invalidMoney(), reason: text);
      }
    });
  });

  group('Money.format', () {
    test('devuelve texto decimal con dos decimales', () {
      expect(Money.fromCents(12345).format(), '123.45');
      expect(Money.fromCents(800).format(), '8.00');
      expect(Money.fromCents(1).format(), '0.01');
      expect(Money.fromCents(0).format(), '0.00');
      expect(Money.fromCents(Money.maxCents).format(), '9999999999.99');
    });

    test('conserva el signo en saldos negativos', () {
      expect(Money.fromCents(-850).format(), '-8.50');
      expect(Money.fromCents(-1).format(), '-0.01');
    });

    test('vuelve al mismo monto tras parsear', () {
      const inputs = <String>['123,45', '0.01', '8.5', '9999999999.99'];
      for (final input in inputs) {
        expect(Money.parse(input).format(), input == '123,45' ? '123.45' : input == '8.5' ? '8.50' : input);
      }
    });
  });

  group('Money operaciones y comparación', () {
    test('suma, resta y niega sin perder centavos', () {
      final a = Money.fromCents(1000);
      final b = Money.fromCents(250);
      expect((a + b).cents, 1250);
      expect((a - b).cents, 750);
      expect((-b).cents, -250);
      expect((b - a).cents, -750);
      expect((-Money.fromCents(0)).cents, 0);
    });

    test('compara por centavos', () {
      final small = Money.fromCents(100);
      final big = Money.fromCents(101);
      expect(small < big, isTrue);
      expect(small <= big, isTrue);
      expect(big > small, isTrue);
      expect(big >= big, isTrue);
      expect(small.compareTo(Money.fromCents(100)), 0);
      expect(small.compareTo(big), lessThan(0));
    });

    test('igualdad y hash por centavos', () {
      expect(Money.fromCents(100), Money.fromCents(100));
      expect(Money.fromCents(100).hashCode, Money.fromCents(100).hashCode);
      expect(Money.fromCents(100) == Money.fromCents(101), isFalse);
      expect(Money.parse('1,00'), const Money.fromCents(100));
    });

    test('expone si es positivo, cero o negativo', () {
      expect(const Money.fromCents(1).isPositive, isTrue);
      expect(const Money.fromCents(0).isZero, isTrue);
      expect(const Money.fromCents(-1).isNegative, isTrue);
    });
  });
}
