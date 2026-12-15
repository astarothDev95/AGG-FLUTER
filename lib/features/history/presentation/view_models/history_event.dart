/// Avisos efímeros que el historial muestra con un snackbar (S8).
sealed class HistoryEvent {
  const HistoryEvent();
}

/// Mensaje de error o validación para mostrar al usuario.
class HistoryErrorMessage extends HistoryEvent {
  const HistoryErrorMessage(this.message);

  final String message;
}
