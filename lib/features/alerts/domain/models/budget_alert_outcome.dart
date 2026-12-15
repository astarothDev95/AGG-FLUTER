import '../budget_alert_messages.dart';

/// Resultado para la interfaz tras evaluar alertas de presupuesto (S10).
enum BudgetAlertOutcome {
  none,
  crossed,
  evaluationFailed;

  /// Aviso que la interfaz muestra como snackbar, o `null` si no hay aviso.
  String? get message => switch (this) {
        BudgetAlertOutcome.none => null,
        BudgetAlertOutcome.crossed => BudgetAlertMessages.crossedNotice,
        BudgetAlertOutcome.evaluationFailed =>
          BudgetAlertMessages.evaluationFailedNotice,
      };
}
