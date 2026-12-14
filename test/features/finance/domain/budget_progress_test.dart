import 'package:agg/features/finance/domain/use_cases/calculate_budget_progress_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final progress = CalculateBudgetProgressUseCase();

  test('calcula gastado, disponible, ratio y porcentaje', () {
    final result = progress(
      limit: const Money.fromCents(10000),
      spent: const Money.fromCents(8000),
    );

    expect(result.spent.cents, 8000);
    expect(result.available.cents, 2000);
    expect(result.ratio, 0.8);
    expect(result.percent, 80);
  });

  test('gastar de más limita el disponible a cero, el ratio a uno y conserva el porcentaje',
      () {
    final result = progress(
      limit: const Money.fromCents(10000),
      spent: const Money.fromCents(15000),
    );

    expect(result.available.cents, 0);
    expect(result.ratio, 1.0);
    expect(result.percent, 150);
  });

  test('gastar exactamente el límite deja disponible cero y completa el ratio',
      () {
    final result = progress(
      limit: const Money.fromCents(10000),
      spent: const Money.fromCents(10000),
    );

    expect(result.available.cents, 0);
    expect(result.ratio, 1.0);
    expect(result.percent, 100);
  });

  test('sin gasto el disponible es el límite completo', () {
    final result = progress(
      limit: const Money.fromCents(5000),
      spent: const Money.fromCents(0),
    );

    expect(result.spent.cents, 0);
    expect(result.available.cents, 5000);
    expect(result.ratio, 0.0);
    expect(result.percent, 0);
  });

  test('trunca el porcentaje en vez de redondearlo', () {
    final repeating = progress(
      limit: const Money.fromCents(300),
      spent: const Money.fromCents(100),
    );
    expect(repeating.ratio, closeTo(1 / 3, 1e-12));
    expect(repeating.percent, 33);

    final half = progress(
      limit: const Money.fromCents(800),
      spent: const Money.fromCents(100),
    );
    expect(half.ratio, 0.125);
    expect(half.percent, 12);

    final twoThirds = progress(
      limit: const Money.fromCents(3),
      spent: const Money.fromCents(2),
    );
    expect(twoThirds.percent, 66);
  });

  test('límite cero no divide por cero y deja disponible en cero', () {
    final result = progress(
      limit: const Money.fromCents(0),
      spent: const Money.fromCents(500),
    );

    expect(result.available.cents, 0);
    expect(result.ratio, 0.0);
    expect(result.percent, 0);
  });
}
