import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/use_cases/calculate_savings_goal_progress_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

FinanceTransaction _tx(
  FinanceTransactionType type,
  int cents,
  DateTime date,
) =>
    FinanceTransaction(
      type: type,
      amount: Money.fromCents(cents),
      categoryId: type == FinanceTransactionType.income ? 'salary' : 'food',
      date: date,
    );

void main() {
  final progress = CalculateSavingsGoalProgressUseCase();

  test('usa ingresos menos gastos de todos los tiempos sin importar la fecha',
      () {
    final result = progress(
      transactions: <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 12000, DateTime(2020, 1, 1)),
        _tx(FinanceTransactionType.expense, 4000, DateTime(2025, 12, 31)),
      ],
      target: const Money.fromCents(10000),
    );

    expect(result.saved.cents, 8000);
    expect(result.target.cents, 10000);
    expect(result.ratio, 0.8);
    expect(result.percent, 80);
    expect(result.isComplete, isFalse);
  });

  test('aquel neto negativo se pisa en cero', () {
    final result = progress(
      transactions: <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 7500, DateTime(2024, 1, 1)),
        _tx(FinanceTransactionType.expense, 9000, DateTime(2024, 1, 2)),
      ],
      target: const Money.fromCents(10000),
    );

    expect(result.saved.cents, 0);
    expect(result.ratio, 0.0);
    expect(result.percent, 0);
    expect(result.isComplete, isFalse);
  });

  test('alcanzar la meta completa y un excedente no altera los centavos guardados',
      () {
    final exact = progress(
      transactions: <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 10000, DateTime(2024, 1, 1)),
      ],
      target: const Money.fromCents(10000),
    );
    expect(exact.saved.cents, 10000);
    expect(exact.ratio, 1.0);
    expect(exact.percent, 100);
    expect(exact.isComplete, isTrue);

    final exceeded = progress(
      transactions: <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 10125, DateTime(2024, 1, 1)),
      ],
      target: const Money.fromCents(10000),
    );
    expect(exceeded.saved.cents, 10125);
    expect(exceeded.ratio, 1.0);
    expect(exceeded.percent, 100);
    expect(exceeded.isComplete, isTrue);
  });

  test('trunca el porcentaje y lo limita a 100', () {
    final third = progress(
      transactions: <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 100, DateTime(2024, 1, 1)),
      ],
      target: const Money.fromCents(300),
    );
    expect(third.ratio, closeTo(1 / 3, 1e-12));
    expect(third.percent, 33);

    final half = progress(
      transactions: <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 100, DateTime(2024, 1, 1)),
      ],
      target: const Money.fromCents(800),
    );
    expect(half.percent, 12);

    final beyond = progress(
      transactions: <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 900, DateTime(2024, 1, 1)),
      ],
      target: const Money.fromCents(300),
    );
    expect(beyond.ratio, 1.0);
    expect(beyond.percent, 100);
  });

  test('datos vacíos y meta cero no dividen por cero', () {
    final empty = progress(
      transactions: const <FinanceTransaction>[],
      target: const Money.fromCents(10000),
    );
    expect(empty.saved.cents, 0);
    expect(empty.ratio, 0.0);
    expect(empty.percent, 0);
    expect(empty.isComplete, isFalse);

    final zeroTarget = progress(
      transactions: <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 500, DateTime(2024, 1, 1)),
      ],
      target: const Money.fromCents(0),
    );
    expect(zeroTarget.ratio, 0.0);
    expect(zeroTarget.percent, 0);
    expect(zeroTarget.isComplete, isFalse);
  });
}
