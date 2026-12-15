import '../entities/account.dart';

/// Consulta y administración de las cuentas del usuario autenticado.
///
/// S3 exige demostrar la consulta de las dos entidades maestras; la
/// implementación remota vive en `data` y no conoce este contrato desde el otro
/// lado: la vista y el ViewModel solo ven esta interfaz.
abstract interface class AccountRepository {
  /// Devuelve las cuentas del usuario autenticado, ordenadas por nombre.
  Future<List<Account>> getAll();

  /// Crea una cuenta del usuario autenticado; el servicio resuelve `user_id`.
  Future<Account> create({required String name});

  /// Elimina una cuenta por [id]; una cuenta en uso falla con el fallo tipado
  /// de fila en uso.
  Future<void> delete(String id);
}
