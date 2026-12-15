import 'package:agg/features/alerts/domain/models/budget_alert_outcome.dart';
import 'package:agg/features/alerts/domain/use_cases/notify_budget_alerts_use_case.dart';
import 'package:agg/features/budgets/domain/entities/budget.dart';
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
  test('una edición que sube el monto cruza el 80% con el delta exacto',
      () async {
    final harness = _AlertHarness();
    harness.budgets.budgets.add(alertBudget(id: 'general'));
    final previous = alertMovement(id: 'm1', cents: 7000);
    final edited = alertMovement(id: 'm1', cents: 8000);
    harness.movements.movements.add(edited);

    final outcome = await harness.useCase(
      alertSaved(movement: edited, previous: previous),
    );

    expect(outcome, BudgetAlertOutcome.crossed);
    expect(
      harness.port.shown.single.body,
      'Se alcanzó el 80% del presupuesto mensual.',
    );
  });

  test('una edición que baja el monto no alerta', () async {
    final harness = _AlertHarness();
    harness.budgets.budgets.add(alertBudget(id: 'general'));
    final previous = alertMovement(id: 'm1', cents: 8000);
    final edited = alertMovement(id: 'm1', cents: 3000);
    harness.movements.movements.add(edited);

    final outcome = await harness.useCase(
      alertSaved(movement: edited, previous: previous),
    );

    expect(outcome, BudgetAlertOutcome.none);
    expect(harness.port.shown, isEmpty);
  });

  test('un repositorio que falla devuelve el segundo aviso sin tocar el gasto',
      () async {
    final harness = _AlertHarness();
    harness.movements.movements.add(alertMovement(id: 'm2', cents: 9000));
    harness.budgets.failures.add(StateError('sin red'));

    final outcome = await harness.useCase(
      alertSaved(movement: alertMovement(id: 'm2', cents: 9000)),
    );

    expect(outcome, BudgetAlertOutcome.evaluationFailed);
    expect(
      outcome.message,
      'El gasto se guardó, pero no se pudo comprobar el presupuesto.',
    );
    expect(harness.movements.movements, hasLength(1));
    expect(harness.port.shown, isEmpty);
  });

  test('un puerto que falla devuelve el segundo aviso y conserva el gasto',
      () async {
    final harness = _AlertHarness();
    harness.budgets.budgets.add(alertBudget(id: 'general'));
    harness.movements.movements.addAll(<RegisteredMovement>[
      alertMovement(id: 'm1', cents: 7900),
      alertMovement(id: 'm2', cents: 100),
    ]);
    harness.port.showFailure = StateError('canal caído');

    final outcome = await harness.useCase(
      alertSaved(movement: alertMovement(id: 'm2', cents: 100)),
    );

    expect(outcome, BudgetAlertOutcome.evaluationFailed);
    expect(
      outcome.message,
      'El gasto se guardó, pero no se pudo comprobar el presupuesto.',
    );
    expect(harness.movements.movements, hasLength(2));
  });

  test('permiso denegado no publica ni falla el cruce', () async {
    final harness = _AlertHarness();
    harness.budgets.budgets.add(alertBudget(id: 'general'));
    harness.movements.movements.addAll(<RegisteredMovement>[
      alertMovement(id: 'm1', cents: 7900),
      alertMovement(id: 'm2', cents: 100),
    ]);
    harness.port.permissionGranted = false;

    final outcome = await harness.useCase(
      alertSaved(movement: alertMovement(id: 'm2', cents: 100)),
    );

    expect(outcome, BudgetAlertOutcome.crossed);
    expect(harness.port.permissionRequests, 1);
    expect(harness.port.shown, isEmpty);
  });

  test('sin presupuestos configurados no alerta ni pide permiso', () async {
    final harness = _AlertHarness();
    harness.movements.movements.addAll(<RegisteredMovement>[
      alertMovement(id: 'm2', cents: 100),
    ]);

    final outcome = await harness.useCase(
      alertSaved(movement: alertMovement(id: 'm2', cents: 100)),
    );

    expect(outcome, BudgetAlertOutcome.none);
    expect(harness.port.permissionRequests, 0);
    expect(harness.budgets.budgets, isEmpty);
    expect(harness.budgets.budgets, isA<List<Budget>>());
  });
}
