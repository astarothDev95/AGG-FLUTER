/// Textos en voseo del formulario de transacción (S7, S14, S16).
abstract final class TransactionFormMessages {
  static const String amountError =
      'Ingresá un monto mayor que cero con hasta dos decimales.';
  static const String categoryError =
      'Seleccioná una categoría del tipo de transacción elegido.';
  static const String accountError = 'Seleccioná una cuenta.';
  static const String categoryNameError =
      'Ingresá un nombre para la categoría.';
  static const String accountNameError = 'Ingresá un nombre para la cuenta.';
  static const String saveFailure =
      'No se pudo guardar. Tus cambios siguen aquí; intentá de nuevo.';
  static const String loadFailure = 'No se pudo cargar la transacción.';
  static const String categoryCreateFailure =
      'No se pudo crear la categoría. Intentá de nuevo.';
  static const String accountCreateFailure =
      'No se pudo crear la cuenta. Intentá de nuevo.';
}
