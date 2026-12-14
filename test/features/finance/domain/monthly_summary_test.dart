import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/use_cases/get_monthly_summary_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

FinanceTransaction _tx(
  FinanceTransactionType type,
  int cents,
  String categoryId,
  DateTime date,
) =>
    FinanceTransaction(
      type: type,
      amount: Money.fromCents(cents),
      categoryId: categoryId,
      date: date,
    );

void main() {
  final getSummary = GetMonthlySummaryUseCase();

  test('totales del mes y comparación contra el mes anterior', () {
    final summary = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 120000, 'salary', DateTime(2026, 9, 1)),
        _tx(FinanceTransactionType.expense, 50000, 'food', DateTime(2026, 9, 10)),
        _tx(FinanceTransactionType.expense, 35750, 'food', DateTime(2026, 9, 30)),
        _tx(FinanceTransactionType.income, 100000, 'salary', DateTime(2026, 8, 1)),
        _tx(FinanceTransactionType.expense, 93200, 'food', DateTime(2026, 8, 31)),
        _tx(FinanceTransactionType.expense, 99999, 'food', DateTime(2026, 10, 1)),
      ],
      month: DateTime(2026, 9, 15),
    );

    expect(summary.month, DateTime(2026, 9, 1));
    expect(summary.income.cents, 120000);
    expect(summary.expense.cents, 85750);
    expect(summary.balance.cents, 34250);
    expect(summary.previousBalance.cents, 6800);
    expect(summary.incomeChangePercent, 20);
    expect(summary.expenseChangePercent, -8);
    expect(summary.hasPreviousData, isTrue);
    expect(summary.expensesByCategory.single.categoryId, 'food');
    expect(summary.expensesByCategory.single.total.cents, 85750);
  });

  test('enero compara contra diciembre del año anterior', () {
    final summary = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 10000, 'food', DateTime(2025, 12, 15)),
        _tx(FinanceTransactionType.expense, 15000, 'food', DateTime(2026, 1, 5)),
      ],
      month: DateTime(2026, 1, 10),
    );

    expect(summary.previousExpense.cents, 10000);
    expect(summary.expenseChangePercent, 50);
  });

  test('sin datos del mes anterior los porcentajes quedan nulos', () {
    final summary = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 850, 'food', DateTime(2026, 9, 14)),
      ],
      month: DateTime(2026, 9, 1),
    );

    expect(summary.expenseChangePercent, isNull);
    expect(summary.incomeChangePercent, isNull);
    expect(summary.hasPreviousData, isFalse);
  });

  test('con datos previos solo de un tipo el otro porcentaje queda nulo', () {
    final summary = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 10000, 'salary', DateTime(2026, 8, 1)),
        _tx(FinanceTransactionType.income, 12000, 'salary', DateTime(2026, 9, 1)),
      ],
      month: DateTime(2026, 9, 1),
    );

    expect(summary.incomeChangePercent, 20);
    expect(summary.expenseChangePercent, isNull);
    expect(summary.hasPreviousData, isTrue);
  });

  test('el saldo negativo se conserva negativo', () {
    final summary = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 10000, 'salary', DateTime(2026, 9, 1)),
        _tx(FinanceTransactionType.expense, 25000, 'food', DateTime(2026, 9, 2)),
      ],
      month: DateTime(2026, 9, 1),
    );

    expect(summary.balance.cents, -15000);
    expect(summary.balance.format(), '-150.00');
  });

  test('redondea medios hacia infinito positivo para percentChange', () {
    final up = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 800, 'food', DateTime(2026, 8, 1)),
        _tx(FinanceTransactionType.expense, 900, 'food', DateTime(2026, 9, 1)),
      ],
      month: DateTime(2026, 9, 1),
    );
    expect(up.expenseChangePercent, 13);

    final downHalf = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 800, 'food', DateTime(2026, 8, 1)),
        _tx(FinanceTransactionType.expense, 700, 'food', DateTime(2026, 9, 1)),
      ],
      month: DateTime(2026, 9, 1),
    );
    expect(downHalf.expenseChangePercent, -12);

    final upHalf = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 2000, 'food', DateTime(2026, 8, 1)),
        _tx(FinanceTransactionType.expense, 2270, 'food', DateTime(2026, 9, 1)),
      ],
      month: DateTime(2026, 9, 1),
    );
    expect(upHalf.expenseChangePercent, 14);

    final downHalfBeyond = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 2000, 'food', DateTime(2026, 8, 1)),
        _tx(FinanceTransactionType.expense, 1730, 'food', DateTime(2026, 9, 1)),
      ],
      month: DateTime(2026, 9, 1),
    );
    expect(downHalfBeyond.expenseChangePercent, -13);
  });

  test('febrero de un año bisiesto incluye el 29 y compara contra enero', () {
    final summary = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 100, 'food', DateTime(2024, 1, 31)),
        _tx(FinanceTransactionType.expense, 250, 'food', DateTime(2024, 2, 29)),
        _tx(FinanceTransactionType.expense, 400, 'food', DateTime(2024, 3, 1)),
      ],
      month: DateTime(2024, 2, 1),
    );

    expect(summary.expense.cents, 250);
    expect(summary.previousExpense.cents, 100);
    expect(summary.expenseChangePercent, 150);
  });

  test('gastos por categoría se ordenan de mayor a menor con empate estable',
      () {
    final summary = getSummary(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 1500, 'B', DateTime(2026, 9, 2)),
        _tx(FinanceTransactionType.expense, 2500, 'A', DateTime(2026, 9, 3)),
        _tx(FinanceTransactionType.expense, 1500, 'C', DateTime(2026, 9, 4)),
        _tx(FinanceTransactionType.expense, 2500, 'D', DateTime(2026, 9, 5)),
      ],
      month: DateTime(2026, 9, 1),
    );

    expect(
      summary.expensesByCategory.map((item) => item.categoryId),
      <String>['A', 'D', 'B', 'C'],
    );
    expect(
      summary.expensesByCategory.map((item) => item.total.cents),
      <int>[2500, 2500, 1500, 1500],
    );
  });
}
