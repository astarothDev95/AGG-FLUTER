/// Textos en español con voseo del presupuesto y la meta de ahorro (S9).
abstract final class BudgetMessages {
  static const String title = 'Presupuesto';
  static const String budgetTab = 'Presupuesto';
  static const String goalTab = 'Meta de ahorro';

  static const String generalTitle = 'Presupuesto mensual';
  static const String spent = 'Gastado';
  static const String available = 'Disponible';
  static const String categories = 'Por categoría';
  static const String addCategoryLimit = 'Añadir límite';
  static const String edit = 'Editar';
  static const String configure = 'Configurar';
  static const String noLimit = '—';
  static const String emptyCategories =
      'Todavía no hay límites por categoría. Agregá un límite para empezar.';

  static const String loadError = 'No se pudo cargar el presupuesto.';
  static const String retry = 'Reintentar';

  static const String editBudgetTitle = 'Configurar presupuesto';
  static const String generalOption = 'Presupuesto general';
  static const String chooseCategory = 'Categoría de gasto';
  static const String amountLabel = 'Límite mensual';
  static const String save = 'Guardar';
  static const String cancel = 'Cancelar';
  static const String saved = 'Presupuesto actualizado';
  static const String validationError =
      'Ingresá un importe válido mayor que cero.';
  static const String saveError = 'No se pudo guardar. Intentá de nuevo.';

  static const String goalTitle = 'Meta de ahorro';
  static const String goalDialogTitle = 'Configurar meta de ahorro';
  static const String goalEmpty =
      'Configurá una meta y avanzá hacia tus objetivos.';
  static const String goalNameLabel = 'Nombre de la meta';
  static const String goalTargetLabel = 'Monto objetivo';
  static const String goalProgressCaption =
      'Tu progreso se calculará automáticamente con tus ahorros.';
  static const String goalValidationError =
      'Ingresá un nombre y un monto objetivo mayor que cero.';
  static const String goalSaveError =
      'No se pudo guardar la meta. Intentá de nuevo.';
  static const String goalSaved = 'Meta de ahorro actualizada';
  static const String goalComplete = 'Meta completada';

  static String percent(int value) => '$value%';

  static String categoryAmounts(String spent, String limit) =>
      '$spent de $limit';

  static String goalAmounts(String saved, String target) =>
      '$saved / $target';
}
