/// Sesión autenticada del usuario (S2).
///
/// Es el valor que la presentación conoce: el identificador del servicio y el
/// correo, sin tokens ni tipos del SDK.
class AuthSession {
  const AuthSession({required this.userId, required this.email});

  /// Identificador del usuario en el servicio remoto.
  final String userId;

  /// Correo con el que se registró; el servicio puede no informarlo.
  final String? email;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthSession && other.userId == userId && other.email == email;

  @override
  int get hashCode => Object.hash(userId, email);

  @override
  String toString() => 'AuthSession(userId: $userId, email: $email)';
}
