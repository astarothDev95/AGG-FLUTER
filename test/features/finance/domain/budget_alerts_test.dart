import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/models/budget_progress.dart';
import 'package:agg/features/finance/domain/use_cases/evaluate_budget_alerts_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

FinanceTransaction _expense(int cents, String categoryId, DateTime date) =>
    FinanceTransaction(
      type: FinanceTransactionType.expense,
      amount: Money.fromCents(cents),
      categoryId: categoryId,
      date: date,
    );

FinanceTransaction _income(int cents, String categoryId, DateTime date) =>
    FinanceTransaction(
      type: FinanceTransactionType.income,
      amount: Money.fromCents(cents),
      categoryId: categoryId,
      date: date,
    );

BudgetLimit _limit(String id, int cents, {String? categoryId}) => BudgetLimit(
      id: id,
      categoryId: categoryId,
      limit: Money.fromCents(cents),
    );

void main() {
  final evaluate = EvaluateBudgetAlertsUseCase();
  final date = DateTime(2026, 10, 15);

  List<BudgetAlert> crossing(
    int before,
    int added, {
    String categoryId = 'food',
  }) {
    final existing = before == 0
        ? const <FinanceTransaction>[]
        : <FinanceTransaction>[_expense(before, categoryId, date)];
    return evaluate(
      input: FinanceTransaction(
        type: FinanceTransactionType.expense,
        amount: Money.fromCents(added),
        categoryId: categoryId,
        date: date,
      ),
      transactions: existing,
      budgets: <BudgetLimit>[
        _limit('general', 10000),
        _limit('food', 10000, categoryId: 'food'),
      ],
    );
  }

  test('solo alerta al cruzar exactamente 80% y 100%', () {
    expect(crossing(7900, 100).map((alert) => alert.thresholdPercent),
        <int>[80, 80]);
    expect(crossing(8000, 100), isEmpty);
    expect(crossing(9900, 100).map((alert) => alert.thresholdPercent),
        <int>[100, 100]);
    expect(crossing(10000, 100), isEmpty);
  });

  test('un salto sobre ambos umbrales informa solo el más alto por presupuesto',
      () {
    final alerts = crossing(0, 15000);

    expect(alerts, hasLength(2));
    expect(alerts.map((alert) => alert.budgetId).toSet(),
        <String>{'general', 'food'});
    expect(alerts.every((alert) => alert.thresholdPercent == 100), isTrue);
    expect(alerts.every((alert) => alert.month == DateTime(2026, 10, 1)), isTrue);
  });

  test('ingresos y presupuestos de otras categorías no alertan', () {
    final budgets = <BudgetLimit>[
      _limit('general', 10000),
      _limit('food', 10000, categoryId: 'food'),
      _limit('other', 10000, categoryId: 'other'),
    ];
    final incomeAlerts = evaluate(
      input: _income(10000, 'salary', date),
      transactions: const <FinanceTransaction>[],
      budgets: budgets,
    );
    expect(incomeAlerts, isEmpty);

    final unrelated = evaluate(
      input: _expense(10000, 'other', date),
      transactions: const <FinanceTransaction>[],
      budgets: budgets,
    );
    expect(
      unrelated.map((alert) => alert.budgetId).toList()..sort(),
      <String>['general', 'other'],
    );
  });

  test('el consumo solo cuenta gastos del mismo mes que la entrada', () {
    final alerts = evaluate(
      input: _expense(100, 'food', date),
      transactions: <FinanceTransaction>[
        _expense(8000, 'food', DateTime(2026, 9, 30)),
        _expense(7900, 'food', DateTime(2026, 10, 1)),
      ],
      budgets: <BudgetLimit>[_limit('general', 10000)],
    );

    expect(alerts, hasLength(1));
    expect(alerts.single.month, DateTime(2026, 10, 1));
  });

  test('un 29 de febrero cuenta en febrero de 2024 y el año cruza en enero',
      () {
    final leapDay = DateTime(2024, 2, 29);
    final leapAlerts = evaluate(
      input: _expense(100, 'food', leapDay),
      transactions: <FinanceTransaction>[
        _expense(7900, 'food', DateTime(2024, 2, 1)),
        _expense(8000, 'food', DateTime(2024, 1, 31)),
      ],
      budgets: <BudgetLimit>[_limit('general', 10000)],
    );
    expect(leapAlerts.single.month, DateTime(2024, 2, 1));

    final yearBoundary = evaluate(
      input: _expense(100, 'food', DateTime(2025, 1, 1)),
      transactions: <FinanceTransaction>[
        _expense(7900, 'food', DateTime(2025, 1, 1)),
        _expense(8000, 'food', DateTime(2024, 12, 31)),
      ],
      budgets: <BudgetLimit>[_limit('general', 10000)],
    );
    expect(yearBoundary.single.month, DateTime(2025, 1, 1));
  });

  test('una edición resta el gasto anterior del mismo mes y alcance', () {
    final old = _expense(5000, 'food', date);
    final edit = _expense(3000, 'food', date);
    final budgets = <BudgetLimit>[
      _limit('general', 10000),
      _limit('food', 10000, categoryId: 'food'),
    ];

    expect(
      evaluate(
        input: edit,
        transactions: <FinanceTransaction>[old],
        budgets: budgets,
        previous: old,
      ),
      isEmpty,
    );

    final increase = _expense(8000, 'food', date);
    expect(
      evaluate(
        input: increase,
        transactions: <FinanceTransaction>[old],
        budgets: budgets,
        previous: old,
      ).map((alert) => alert.thresholdPercent),
      <int>[80, 80],
    );

    final movedDate = _expense(8000, 'food', DateTime(2026, 11, 15));
    final movedAlerts = evaluate(
      input: movedDate,
      transactions: <FinanceTransaction>[old],
      budgets: budgets,
      previous: old,
    );
    expect(movedAlerts.map((alert) => alert.budgetId).toList()..sort(),
        <String>['food', 'general']);
    expect(movedAlerts.every((alert) => alert.month == DateTime(2026, 11, 1)),
        isTrue);

    final movedCategory = _expense(8000, 'transport', date);
    expect(
      evaluate(
        input: movedCategory,
        transactions: <FinanceTransaction>[old],
        budgets: budgets,
        previous: old,
      ).map((alert) => alert.budgetId),
      <String>['general'],
    );

    final asIncome = FinanceTransaction(
      type: FinanceTransactionType.income,
      amount: Money.fromCents(8000),
      categoryId: 'food',
      date: date,
    );
    expect(
      evaluate(
        input: asIncome,
        transactions: <FinanceTransaction>[old],
        budgets: budgets,
        previous: old,
      ),
      isEmpty,
    );

    expect(
      evaluate(
        input: _expense(5000, 'food', date),
        transactions: <FinanceTransaction>[old],
        budgets: budgets,
        previous: old,
      ),
      isEmpty,
      reason: 'una edición que no cambia el monto no alerta',
    );
  });

  test('ediciones en o bajo un umbral ya alcanzado no repiten alertas', () {
    final budgets = <BudgetLimit>[
      _limit('general', 10000),
      _limit('food', 10000, categoryId: 'food'),
    ];
    for (final pair in <(int, int)>[(8000, 8000), (10000, 10000), (10000, 8000)]) {
      final previous = _expense(pair.$1, 'food', date);
      final input = FinanceTransaction(
        type: FinanceTransactionType.expense,
        amount: Money.fromCents(pair.$2),
        categoryId: 'food',
        date: date,
      );
      expect(
        evaluate(
          input: input,
          transactions: <FinanceTransaction>[previous],
          budgets: budgets,
          previous: previous,
        ),
        isEmpty,
        reason: '${pair.$1} a ${pair.$2} no debe repetir alerta',
      );
    }
  });

  test('subir por encima de un umbral ya alcanzado no vuelve a alertar', () {
    final previous = _expense(8000, 'food', date);
    final input = FinanceTransaction(
      type: FinanceTransactionType.expense,
      amount: Money.fromCents(8100),
      categoryId: 'food',
      date: date,
    );

    expect(
      evaluate(
        input: input,
        transactions: <FinanceTransaction>[previous],
        budgets: <BudgetLimit>[
          _limit('general', 10000),
          _limit('food', 10000, categoryId: 'food'),
        ],
        previous: previous,
      ),
      isEmpty,
    );
  });

  test('bajar el gasto nunca alerta', () {
    final previous = _expense(8000, 'food', date);
    final input = FinanceTransaction(
      type: FinanceTransactionType.expense,
      amount: Money.fromCents(100),
      categoryId: 'food',
      date: date,
    );

    expect(
      evaluate(
        input: input,
        transactions: <FinanceTransaction>[previous],
        budgets: <BudgetLimit>[_limit('general', 10000)],
        previous: previous,
      ),
      isEmpty,
    );
  });

  test('ignora presupuestos con límite cero o negativo', () {
    final alerts = evaluate(
      input: _expense(10000, 'food', date),
      transactions: const <FinanceTransaction>[],
      budgets: <BudgetLimit>[
        _limit('zero', 0),
        _limit('negative', -100),
      ],
    );

    expect(alerts, isEmpty);
  });

  test('la aritmética entera exacta cruza en el centavo correcto', () {
    final justBelow = evaluate(
      input: _expense(266, 'food', date),
      transactions: const <FinanceTransaction>[],
      budgets: <BudgetLimit>[_limit('general', 333)],
    );
    expect(justBelow, isEmpty);

    final crossing = evaluate(
      input: _expense(267, 'food', date),
      transactions: const <FinanceTransaction>[],
      budgets: <BudgetLimit>[_limit('general', 333)],
    );
    expect(crossing.single.thresholdPercent, 80);
  });

  test('soporta el máximo de numeric(12,2) sin desbordar', () {
    final alerts = evaluate(
      input: _expense(Money.maxCents, 'food', date),
      transactions: const <FinanceTransaction>[],
      budgets: <BudgetLimit>[_limit('general', Money.maxCents)],
    );

    expect(alerts.single.thresholdPercent, 100);
  });
}
