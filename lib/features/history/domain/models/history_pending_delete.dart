/// Eliminación diferida en curso (S8): la fila está oculta y el aviso permite
/// deshacer o confirmar el borrado remoto.
class HistoryPendingDelete {
  const HistoryPendingDelete({required this.token, required this.movementId});

  /// Identificador de esta solicitud; sólo el aviso con el mismo token resuelve.
  final int token;

  final String movementId;
}
