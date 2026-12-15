/// Textos del historial en español con voseo (S8, Open points).
abstract final class HistoryMessages {
  static const String title = 'Historial';
  static const String all = 'Todos';
  static const String income = 'Ingresos';
  static const String expense = 'Egresos';

  static const String dateFilter = 'Fecha';
  static const String dateFrom = 'Fecha inicial';
  static const String dateTo = 'Fecha final';
  static const String dateDialogTitle = 'Elegí un rango de fechas';
  static const String dateRangeError =
      'La fecha inicial no puede ser posterior a la final.';

  static const String categoryFilter = 'Categoría';
  static const String allCategories = 'Todas las categorías';
  static const String searchCategory = 'Buscar por categoría';
  static const String clearFilters = 'Limpiar filtros';

  static const String edit = 'Editar';
  static const String delete = 'Eliminar';
  static const String cancel = 'Cancelar';
  static const String apply = 'Aplicar';
  static const String retry = 'Reintentar';

  static const String emptyAll = 'Todavía no hay transacciones.';
  static const String emptyFiltered =
      'No hay transacciones para estos filtros.';
  static const String loadError = 'No se pudo cargar el historial.';
  static const String deleteError =
      'No se pudo eliminar la transacción. Volvé a intentarlo.';
  static const String undoMessage =
      'Transacción oculta. Se eliminará al cerrar este aviso.';
  static const String undo = 'Deshacer';
}
