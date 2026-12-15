/// Textos de las notificaciones y avisos de presupuesto (S10).
abstract final class BudgetAlertMessages {
  static const String channelName = 'Alertas de presupuesto';
  static const String notificationTitle = 'Presupuesto';
  static const String crossedNotice =
      'Se cruzó un umbral de presupuesto. Revisá tu progreso.';
  static const String evaluationFailedNotice =
      'El gasto se guardó, pero no se pudo comprobar el presupuesto.';

  /// Arma el cuerpo de la notificación con el nombre del presupuesto.
  ///
  /// El presupuesto general se nombra «mensual»; el de categoría usa el
  /// nombre de la categoría. Nunca imprime el mes.
  static String notificationBody({
    required int thresholdPercent,
    String? categoryName,
  }) {
    if (categoryName == null) {
      return 'Se alcanzó el $thresholdPercent% del presupuesto mensual.';
    }
    return 'Se alcanzó el $thresholdPercent% del presupuesto de $categoryName.';
  }
}
