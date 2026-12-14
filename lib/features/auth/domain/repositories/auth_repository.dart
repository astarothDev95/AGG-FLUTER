import '../entities/auth_session.dart';

/// Registro, inicio y cierre de sesión contra el servicio (S2).
///
/// La implementación remota vive en `data` y abstrae el SDK; la presentación
/// solo ve este contrato.
abstract interface class AuthRepository {
  /// Sesión que el servicio restauró desde el almacenamiento seguro, o nulo si
  /// no hay sesión guardada o ya no es válida.
  Future<AuthSession?> currentSession();

  /// Cambios de sesión que decide el servicio: la sesión vigente, o nulo cuando
  /// la descartó (por ejemplo, porque el token de refresco venció) — S2.
  Stream<AuthSession?> get sessionChanges;

  /// Registra la cuenta y devuelve la sesión; nulo cuando el servicio pide
  /// confirmar el correo antes de poder ingresar.
  Future<AuthSession?> signUp({
    required String email,
    required String password,
    required String name,
  });

  /// Inicia sesión y devuelve la sesión.
  Future<AuthSession> signIn({
    required String email,
    required String password,
  });

  /// Cierra la sesión en el servicio y en el dispositivo.
  Future<void> signOut();
}
