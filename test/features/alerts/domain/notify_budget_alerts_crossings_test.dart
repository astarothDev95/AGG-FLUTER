import 'package:agg/features/alerts/domain/models/budget_alert_outcome.dart';
import 'package:agg/features/alerts/domain/use_cases/notify_budget_alerts_use_case.dart';
import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/use_cases/evaluate_budget_alerts_use_case.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/use_cases/get_remote_movements_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/alert_doubles.dart';

class _AlertHarness {
  final budgets = FakeAlertBudgetRepository();
  final categories = FakeAlertCategoryRepository();
  final movements = FakeAlertMovementRepository();
  final port = FakeNotificationPort();

  late final NotifyBudgetAlertsUseCase useCase = NotifyBudgetAlertsUseCase(
    budgets: budgets,
    categories: categories,
    movements: GetRemoteMovementsUseCase(movements),
    evaluate: EvaluateBudgetAlertsUseCase(),
    notifications: port,
  );
}

void main() {
  test('cruza solo el 80% y notifica el presupuesto general', () async {
    final harness = _AlertHarness();
    harness.budgets.budgets.add(alertBudget(id: 'general'));
    harness.movements.movements.addAll(<RegisteredMovement>[
      alertMovement(id: 'm1', cents: 7900),
      alertMovement(id: 'm2', cents: 100),
    ]);
    final saved = alertSaved(movement: alertMovement(id: 'm2', cents: 100));

    final outcome = await harness.useCase(saved);

    expect(outcome, BudgetAlertOutcome.crossed);
    expect(harness.port.shown, hasLength(1));
    expect(
      harness.port.shown.single.body,
      'Se alcanzó el 80% del presupuesto mensual.',
    );
  });

  test('cruza solo el 100% cuando el 80% ya estaba alcanzado', () async {
    final harness = _AlertHarness();
    harness.budgets.budgets.add(alertBudget(id: 'general'));
    harness.movements.movements.addAll(<RegisteredMovement>[
      alertMovement(id: 'm1', cents: 8500),
      alertMovement(id: 'm2', cents: 1500),
    ]);
    final saved = alertSaved(movement: alertMovement(id: 'm2', cents: 1500));

    final outcome = await harness.useCase(saved);

    expect(outcome, BudgetAlertOutcome.crossed);
    expect(
      harness.port.shown.single.body,
      'Se alcanzó el 100% del presupuesto mensual.',
    );
  });

  test('un salto sobre ambos umbrales informa solo el más alto', () async {
    final harness = _AlertHarness();
    harness.budgets.budgets.add(alertBudget(id: 'general'));
    harness.movements.movements.add(alertMovement(id: 'm2', cents: 15000));
    final saved = alertSaved(movement: alertMovement(id: 'm2', cents: 15000));

    final outcome = await harness.useCase(saved);

    expect(outcome, BudgetAlertOutcome.crossed);
    expect(harness.port.shown, hasLength(1));
    expect(
      harness.port.shown.single.body,
      'Se alcanzó el 100% del presupuesto mensual.',
    );
  });

  test('un umbral ya alcanzado no vuelve a alertar', () async {
    final harness = _AlertHarness();
    harness.budgets.budgets.add(alertBudget(id: 'general'));
    harness.movements.movements.addAll(<RegisteredMovement>[
      alertMovement(id: 'm1', cents: 8000),
      alertMovement(id: 'm2', cents: 500),
    ]);
    final saved = alertSaved(movement: alertMovement(id: 'm2', cents: 500));

    final outcome = await harness.useCase(saved);

    expect(outcome, BudgetAlertOutcome.none);
    expect(harness.port.permissionRequests, 0);
    expect(harness.port.shown, isEmpty);
  });

  test('un ingreso nunca alerta', () async {
    final harness = _AlertHarness();
    harness.budgets.budgets.add(alertBudget(id: 'general'));
    harness.movements.movements.add(
      alertMovement(
        id: 'm2',
        type: CategoryType.income,
        cents: 15000,
      ),
    );
    final saved = alertSaved(
      movement: alertMovement(
        id: 'm2',
        type: CategoryType.income,
        cents: 15000,
      ),
    );

    final outcome = await harness.useCase(saved);

    expect(outcome, BudgetAlertOutcome.none);
    expect(harness.port.shown, isEmpty);
  });

  test('el presupuesto general y el de categoría cruzan a la vez', () async {
    final harness = _AlertHarness();
    harness.categories.categories.add(
      alertCategory(id: 'food', name: 'Comida'),
    );
    harness.budgets.budgets.addAll(<Budget>[
      alertBudget(id: 'general'),
      alertBudget(id: 'food-budget', categoryId: 'food'),
    ]);
    harness.movements.movements.addAll(<RegisteredMovement>[
      alertMovement(id: 'm1', cents: 7900),
      alertMovement(id: 'm2', cents: 100),
    ]);
    final saved = alertSaved(movement: alertMovement(id: 'm2', cents: 100));

    final outcome = await harness.useCase(saved);

    expect(outcome, BudgetAlertOutcome.crossed);
    expect(harness.port.shown, hasLength(2));
    expect(
      harness.port.shown.map((notification) => notification.body).toSet(),
      <String>{
        'Se alcanzó el 80% del presupuesto mensual.',
        'Se alcanzó el 80% del presupuesto de Comida.',
      },
    );
    expect(
      harness.port.shown.every(
        (notification) => notification.title == 'Presupuesto',
      ),
      isTrue,
    );
  });
}
