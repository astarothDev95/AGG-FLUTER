import '../entities/category.dart';

/// Consulta de las categorías del usuario autenticado.
///
/// S3 exige demostrar la consulta de las dos entidades maestras; la
/// implementación remota vive en `data` y la vista solo ve este contrato.
abstract interface class CategoryRepository {
  /// Devuelve las categorías del usuario autenticado, ordenadas por nombre.
  Future<List<Category>> getAll();
}
