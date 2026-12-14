import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/use_cases/build_dashboard_use_case.dart';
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
  final build = BuildDashboardUseCase();

  test('balance de todos los tiempos y métricas solo del mes pedido', () {
    final snapshot = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 50000, 'salary', DateTime(2024, 12, 31)),
        _tx(FinanceTransactionType.expense, 12000, 'food', DateTime(2025, 1, 1)),
        _tx(FinanceTransactionType.income, 8000, 'salary', DateTime(2025, 1, 31)),
        _tx(FinanceTransactionType.expense, 3000, 'food', DateTime(2025, 2, 1)),
      ],
      month: DateTime(2025, 1, 15),
    );

    expect(snapshot.balance.cents, 43000);
    expect(snapshot.monthIncome.cents, 8000);
    expect(snapshot.monthExpense.cents, 12000);
    expect(snapshot.categorySpending, hasLength(1));
    expect(snapshot.categorySpending.single.categoryId, 'food');
    expect(snapshot.categorySpending.single.total.cents, 12000);
    expect(snapshot.previousMonthExpense, isNull);
  });

  test('el mes anterior usa el calendario y queda nulo cuando es cero', () {
    final snapshot = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 2500, 'food', DateTime(2025, 1, 31)),
        _tx(FinanceTransactionType.expense, 4000, 'transport', DateTime(2025, 3, 1)),
      ],
      month: DateTime(2025, 2, 28),
    );

    expect(snapshot.monthExpense.cents, 0);
    expect(snapshot.previousMonthExpense?.cents, 2500);
    expect(snapshot.categorySpending, isEmpty);
    expect(snapshot.topCategories, isEmpty);
    expect(snapshot.donutSlices, isEmpty);
  });

  test('incluye límites de mes y excluye diciembre y febrero adyacentes',
      () {
    final snapshot = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 101, 'food', DateTime(2024, 12, 1)),
        _tx(FinanceTransactionType.expense, 202, 'food', DateTime(2024, 12, 31)),
        _tx(FinanceTransactionType.expense, 303, 'food', DateTime(2025, 1, 1)),
        _tx(FinanceTransactionType.expense, 404, 'food', DateTime(2025, 1, 31)),
        _tx(FinanceTransactionType.expense, 505, 'food', DateTime(2025, 2, 1)),
      ],
      month: DateTime(2025, 1, 31),
    );

    expect(snapshot.monthExpense.cents, 707);
    expect(snapshot.previousMonthExpense?.cents, 303);
    expect(snapshot.categorySpending.single.total.cents, 707);
  });

  test('enero compara contra diciembre del año anterior y diciembre contra noviembre',
      () {
    final january = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 900, 'food', DateTime(2024, 12, 31)),
        _tx(FinanceTransactionType.expense, 300, 'food', DateTime(2025, 1, 10)),
      ],
      month: DateTime(2025, 1, 1),
    );
    expect(january.previousMonthExpense?.cents, 900);
    expect(january.monthExpense.cents, 300);

    final december = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 700, 'food', DateTime(2024, 11, 30)),
        _tx(FinanceTransactionType.expense, 300, 'food', DateTime(2024, 12, 1)),
      ],
      month: DateTime(2024, 12, 31),
    );
    expect(december.previousMonthExpense?.cents, 700);
    expect(december.monthExpense.cents, 300);
  });

  test('un 29 de febrero pertenece a febrero de 2024 y no a marzo', () {
    final leap = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 100, 'food', DateTime(2024, 1, 31)),
        _tx(FinanceTransactionType.expense, 250, 'food', DateTime(2024, 2, 29)),
        _tx(FinanceTransactionType.expense, 400, 'food', DateTime(2024, 3, 1)),
      ],
      month: DateTime(2024, 2, 1),
    );

    expect(leap.monthExpense.cents, 250);
    expect(leap.previousMonthExpense?.cents, 100);

    final march = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 250, 'food', DateTime(2024, 2, 29)),
        _tx(FinanceTransactionType.expense, 400, 'food', DateTime(2024, 3, 1)),
      ],
      month: DateTime(2024, 3, 15),
    );
    expect(march.monthExpense.cents, 400);
    expect(march.previousMonthExpense?.cents, 250);
  });

  test('datos vacíos producen ceros y listas vacías', () {
    final snapshot = build(const <FinanceTransaction>[], month: DateTime(2025, 1, 1));

    expect(snapshot.balance.cents, 0);
    expect(snapshot.monthIncome.cents, 0);
    expect(snapshot.monthExpense.cents, 0);
    expect(snapshot.categorySpending, isEmpty);
    expect(snapshot.topCategories, isEmpty);
    expect(snapshot.donutSlices, isEmpty);
    expect(snapshot.previousMonthExpense, isNull);
  });

  test('un mes solo con ingresos tiene denominador de gastos cero sin slices',
      () {
    final snapshot = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.income, 5000, 'salary', DateTime(2025, 1, 1)),
      ],
      month: DateTime(2025, 1, 1),
    );

    expect(snapshot.monthIncome.cents, 5000);
    expect(snapshot.monthExpense.cents, 0);
    expect(snapshot.categorySpending, isEmpty);
    expect(snapshot.topCategories, isEmpty);
    expect(snapshot.donutSlices, isEmpty);
  });

  test('ordena por gasto descendente, empata por orden de entrada y top 4 comparte el total',
      () {
    final snapshot = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 3000, 'C', DateTime(2025, 1, 2)),
        _tx(FinanceTransactionType.expense, 2500, 'A', DateTime(2025, 1, 3)),
        _tx(FinanceTransactionType.expense, 2500, 'E', DateTime(2025, 1, 4)),
        _tx(FinanceTransactionType.expense, 1500, 'B', DateTime(2025, 1, 5)),
        _tx(FinanceTransactionType.expense, 500, 'D', DateTime(2025, 1, 6)),
        _tx(FinanceTransactionType.income, 9999, 'salary', DateTime(2025, 1, 7)),
      ],
      month: DateTime(2025, 1, 1),
    );

    expect(
      snapshot.categorySpending.map((item) => item.categoryId),
      <String>['C', 'A', 'E', 'B', 'D'],
    );
    expect(
      snapshot.topCategories.map((item) => item.categoryId),
      <String>['C', 'A', 'E', 'B'],
    );
    expect(
      snapshot.topCategories.map((item) => item.percent),
      <int>[30, 25, 25, 15],
    );
    expect(snapshot.topCategories.first.total.cents, 3000);
  });

  test('redondea la participación con medios hacia arriba', () {
    final snapshot = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 100, 'small', DateTime(2025, 1, 1)),
        _tx(FinanceTransactionType.expense, 700, 'big', DateTime(2025, 1, 2)),
      ],
      month: DateTime(2025, 1, 1),
    );

    expect(
      snapshot.topCategories.map((item) => item.categoryId),
      <String>['big', 'small'],
    );
    expect(
      snapshot.topCategories.map((item) => item.percent),
      <int>[88, 13],
    );
  });

  test('los slices del donut cubren todas las categorías del mes en 360 grados',
      () {
    final snapshot = build(
      <FinanceTransaction>[
        _tx(FinanceTransactionType.expense, 3000, 'C', DateTime(2025, 1, 2)),
        _tx(FinanceTransactionType.expense, 2500, 'A', DateTime(2025, 1, 3)),
        _tx(FinanceTransactionType.expense, 2500, 'E', DateTime(2025, 1, 4)),
        _tx(FinanceTransactionType.expense, 1500, 'B', DateTime(2025, 1, 5)),
        _tx(FinanceTransactionType.expense, 500, 'D', DateTime(2025, 1, 6)),
      ],
      month: DateTime(2025, 1, 1),
    );

    expect(snapshot.donutSlices, hasLength(5));
    expect(snapshot.donutSlices.map((slice) => slice.categoryId).toList(),
        <String>['C', 'A', 'E', 'B', 'D']);
    expect(snapshot.donutSlices.first.startDegrees, -90.0);
    expect(snapshot.donutSlices.first.fraction, closeTo(0.3, 1e-12));
    expect(snapshot.donutSlices.first.sweepDegrees, closeTo(108.0, 1e-9));
    expect(snapshot.donutSlices.last.sweepDegrees, closeTo(18.0, 1e-9));
    expect(
      snapshot.donutSlices.fold<double>(0, (sum, slice) => sum + slice.sweepDegrees),
      closeTo(360.0, 1e-9),
    );
    expect(
      snapshot.donutSlices.last.startDegrees + snapshot.donutSlices.last.sweepDegrees,
      closeTo(270.0, 1e-9),
    );
  });
}
