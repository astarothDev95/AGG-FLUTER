/// Textos en español con voseo de «Más» (S11, S14, S16).
abstract final class MoreMessages {
  static const String title = 'Más';
  static const String summaryTitle = 'Resumen mensual';
  static const String summaryDescription =
      'Compara ingresos, gastos y balance con el mes anterior';
  static const String categoriesTitle = 'Categorías';
  static const String categoriesDescription = 'Crea y organiza tus categorías';
  static const String accountsTitle = 'Cuentas';
  static const String accountsDescription = 'Administra tus cuentas';
  static const String aboutTitle = 'Acerca de AGG';
  static const String aboutDescription = 'Versión, equipo y propósito de la app';
  static const String close = 'Cerrar';
  static const String retry = 'Reintentar';
  static const String cancel = 'Cancelar';
  static const String delete = 'Eliminar';

  static String aboutBody(String version) =>
      'AGG te ayuda a registrar, categorizar y visualizar tus ingresos y '
      'gastos para mantener el control de tu presupuesto de forma simple y '
      'visual. Tus datos se guardan en la nube y se sincronizan con tu '
      'cuenta.\n\nVersión $version\n\n'
      'Danny Espinoza · Raúl Cedeño · Wagner Zambrano';

  // Resumen mensual
  static const String previousMonth = 'Mes anterior';
  static const String nextMonth = 'Mes siguiente';
  static const String balance = 'Balance del mes';
  static const String income = 'Ingresos';
  static const String expenses = 'Gastos';
  static const String noComparison = 'Sin datos del mes anterior';
  static const String insightTitle = 'Resumen del mes';
  static const String byCategory = 'Gastos por categoría';
  static const String noExpenses = 'No hay gastos en este mes.';
  static const String noMovements = 'No hay movimientos registrados en este mes.';
  static const String summaryLoadError = 'No se pudo cargar el resumen.';

  static String vsPrevious(String amount) => 'vs. mes anterior: $amount';
  static String changeUp(int percent) => '↑ $percent%';
  static String changeDown(int percent) => '↓ $percent%';
  static String share(int percent) => '$percent%';

  // Categorías
  static const String categoryExpenses = 'Gastos';
  static const String categoryIncome = 'Ingresos';
  static const String categoryAdd = 'Nueva categoría';
  static const String categoryDefault = 'Predefinida';
  static const String categoryDeleteTitle = '¿Eliminar categoría?';
  static const String categoryDeleted = 'Categoría eliminada';
  static const String categoryInUse =
      'No se puede eliminar: tiene transacciones registradas.';
  static const String categoryIsDefault =
      'Las categorías predefinidas no se pueden eliminar.';
  static const String categoriesLoadError =
      'No se pudieron cargar las categorías.';
  static const String categoriesEmpty = 'Aún no hay categorías de este tipo.';
  static const String categoryDeleteFallback =
      'No se pudo eliminar la categoría. Intentá de nuevo.';

  static String categoryDeleteBody(String name) =>
      'Se eliminará «$name». Esta acción no se puede deshacer.';

  // Cuentas
  static const String accountAdd = 'Nueva cuenta';
  static const String accountDeleteTitle = '¿Eliminar cuenta?';
  static const String accountDeleted = 'Cuenta eliminada';
  static const String accountsLoadError = 'No se pudieron cargar las cuentas.';
  static const String accountsEmpty =
      'Aún no hay cuentas. Creá una para empezar.';
  static const String accountDeleteFallback =
      'No se pudo eliminar la cuenta. Intentá de nuevo.';

  static String accountDeleteBody(String name) =>
      'Se eliminará «$name». Esta acción no se puede deshacer.';
}
