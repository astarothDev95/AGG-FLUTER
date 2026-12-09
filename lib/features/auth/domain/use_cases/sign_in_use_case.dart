import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';
import '../values/auth_credentials_rules.dart';

/// Inicia sesión aplicando las reglas de correo y contraseña.
class SignInUseCase {
  SignInUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call({
    required String email,
    required String password,
  }) async =>
      _repository.signIn(
        email: AuthCredentialsRules.requireEmail(email),
        password: AuthCredentialsRules.requirePassword(password),
      );
}
