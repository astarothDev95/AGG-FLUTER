import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';
import '../values/auth_credentials_rules.dart';

/// Registra una cuenta aplicando las reglas de correo y contraseña.
class SignUpUseCase {
  SignUpUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSession?> call({
    required String email,
    required String password,
    required String name,
  }) async =>
      _repository.signUp(
        email: AuthCredentialsRules.requireEmail(email),
        password: AuthCredentialsRules.requirePassword(password),
        name: AuthCredentialsRules.requireDisplayName(name),
      );
}
