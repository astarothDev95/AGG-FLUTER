/// Resultado de eliminar una categoría o una cuenta (S11, S14).
enum MoreDeleteResult { deleted, inUse, isDefault, notFound, failed }

/// Resultado con el mensaje para la interfaz y si conviene ofrecer reintento.
class DeleteOutcome {
  const DeleteOutcome(
    this.result, {
    this.message,
    this.canRetry = false,
  });

  final MoreDeleteResult result;
  final String? message;
  final bool canRetry;

  bool get isDeleted => result == MoreDeleteResult.deleted;
}
