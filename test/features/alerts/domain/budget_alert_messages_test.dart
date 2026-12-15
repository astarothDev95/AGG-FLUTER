import 'package:agg/features/alerts/domain/budget_alert_messages.dart';
import 'package:agg/features/alerts/domain/models/budget_alert_outcome.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nombra el presupuesto general como mensual y no imprime el mes', () {
    expect(
      BudgetAlertMessages.notificationBody(thresholdPercent: 80),
      'Se alcanzó el 80% del presupuesto mensual.',
    );
    expect(
      BudgetAlertMessages.notificationBody(thresholdPercent: 100),
      'Se alcanzó el 100% del presupuesto mensual.',
    );
  });

  test('nombra la categoría del presupuesto por categoría', () {
    expect(
      BudgetAlertMessages.notificationBody(
        thresholdPercent: 80,
        categoryName: 'Comida',
      ),
      'Se alcanzó el 80% del presupuesto de Comida.',
    );
  });

  test('expone canal, título y avisos en voseo', () {
    expect(BudgetAlertMessages.channelName, 'Alertas de presupuesto');
    expect(BudgetAlertMessages.notificationTitle, 'Presupuesto');
    expect(
      BudgetAlertOutcome.crossed.message,
      'Se cruzó un umbral de presupuesto. Revisá tu progreso.',
    );
    expect(
      BudgetAlertOutcome.evaluationFailed.message,
      'El gasto se guardó, pero no se pudo comprobar el presupuesto.',
    );
    expect(BudgetAlertOutcome.none.message, isNull);
  });
}
