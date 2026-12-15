import '../entities/category.dart';

/// Consulta y administración de las categorías del usuario autenticado.
///
/// S3 exige demostrar la consulta de las dos entidades maestras; la
/// implementación remota vive en `data` y la vista solo ve este contrato.
abstract interface class CategoryRepository {
  /// Devuelve las categorías del usuario autenticado, ordenadas por nombre.
  Future<List<Category>> getAll();

  /// Crea una categoría personalizada del usuario autenticado.
  ///
  /// El servicio resuelve el dueño (`user_id`) y la categoría nunca se crea
  /// como predefinida (`is_default = false`).
  Future<Category> create({
    required String name,
    required CategoryType type,
    required CategoryIcon iconKey,
    required int colour,
  });

  /// Elimina una categoría por [id].
  ///
  /// El servicio rechaza las predefinidas con un fallo tipado y las que tienen
  /// movimientos con el fallo tipado de fila en uso.
  Future<void> delete(String id);
}
