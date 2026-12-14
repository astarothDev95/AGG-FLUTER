import 'package:agg/features/finance/domain/models/month_expense_comparison.dart';
import 'package:agg/features/finance/domain/use_cases/compare_month_expenses_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final compare = CompareMonthExpensesUseCase();

  test('sin gastos previos o con previo cero no hay comparación', () {
    final missing = compare(
      current: const Money.fromCents(8500),
      previous: null,
    );
    expect(missing.kind, MonthExpenseComparisonKind.noReference);
    expect(missing.percent, isNull);
    expect(missing.message, 'Sin gastos del mes anterior para comparar.');

    final zero = compare(
      current: const Money.fromCents(8500),
      previous: const Money.fromCents(0),
    );
    expect(zero.kind, MonthExpenseComparisonKind.noReference);
    expect(zero.percent, isNull);
    expect(zero.message, 'Sin gastos del mes anterior para comparar.');
  });

  test('gastar lo mismo produce el mensaje de igualdad', () {
    final comparison = compare(
      current: const Money.fromCents(10000),
      previous: const Money.fromCents(10000),
    );

    expect(comparison.kind, MonthExpenseComparisonKind.same);
    expect(comparison.percent, 0);
    expect(comparison.message, 'Has gastado lo mismo que el mes anterior.');
  });

  test('gastar menos usa el porcentaje positivo y el mensaje de menos', () {
    final comparison = compare(
      current: const Money.fromCents(8000),
      previous: const Money.fromCents(10000),
    );

    expect(comparison.kind, MonthExpenseComparisonKind.less);
    expect(comparison.percent, 20);
    expect(comparison.message, 'Has gastado 20% menos que el mes anterior.');
  });

  test('gastar más usa el porcentaje negativo y muestra su valor absoluto',
      () {
    final comparison = compare(
      current: const Money.fromCents(12000),
      previous: const Money.fromCents(10000),
    );

    expect(comparison.kind, MonthExpenseComparisonKind.more);
    expect(comparison.percent, -20);
    expect(comparison.message, 'Has gastado 20% más que el mes anterior.');
  });

  test('redondea medios hacia infinito positivo (como roundToInt)', () {
    final less = compare(
      current: const Money.fromCents(700),
      previous: const Money.fromCents(800),
    );
    expect(less.kind, MonthExpenseComparisonKind.less);
    expect(less.percent, 13);
    expect(less.message, 'Has gastado 13% menos que el mes anterior.');

    final more = compare(
      current: const Money.fromCents(900),
      previous: const Money.fromCents(800),
    );
    expect(more.kind, MonthExpenseComparisonKind.more);
    expect(more.percent, -12);
    expect(more.message, 'Has gastado 12% más que el mes anterior.');

    final moreHalf = compare(
      current: const Money.fromCents(2270),
      previous: const Money.fromCents(2000),
    );
    expect(moreHalf.kind, MonthExpenseComparisonKind.more);
    expect(moreHalf.percent, -13);
    expect(moreHalf.message, 'Has gastado 13% más que el mes anterior.');

    final lessHalf = compare(
      current: const Money.fromCents(1730),
      previous: const Money.fromCents(2000),
    );
    expect(lessHalf.kind, MonthExpenseComparisonKind.less);
    expect(lessHalf.percent, 14);
    expect(lessHalf.message, 'Has gastado 14% menos que el mes anterior.');
  });

  test('medios negativos pequeños se redondean hacia arriba y no hacia abajo',
      () {
    final half = compare(
      current: const Money.fromCents(2010),
      previous: const Money.fromCents(2000),
    );
    expect(half.percent, 0);
    expect(half.kind, MonthExpenseComparisonKind.same);
    expect(half.message, 'Has gastado lo mismo que el mes anterior.');

    final positiveHalf = compare(
      current: const Money.fromCents(1990),
      previous: const Money.fromCents(2000),
    );
    expect(positiveHalf.percent, 1);
    expect(positiveHalf.kind, MonthExpenseComparisonKind.less);
    expect(
      positiveHalf.message,
      'Has gastado 1% menos que el mes anterior.',
    );
  });

  test('un porcentaje que redondea a cero cae en la rama de igualdad', () {
    final comparison = compare(
      current: const Money.fromCents(10040),
      previous: const Money.fromCents(10000),
    );

    expect(comparison.kind, MonthExpenseComparisonKind.same);
    expect(comparison.percent, 0);
    expect(comparison.message, 'Has gastado lo mismo que el mes anterior.');
  });

  test('gastar todo cuando había gasto previo informa 100% menos', () {
    final comparison = compare(
      current: const Money.fromCents(0),
      previous: const Money.fromCents(5000),
    );

    expect(comparison.kind, MonthExpenseComparisonKind.less);
    expect(comparison.percent, 100);
    expect(comparison.message, 'Has gastado 100% menos que el mes anterior.');
  });
}
