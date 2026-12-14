/// Sesión autenticada del usuario (S2).
///
/// Es el valor que la presentación conoce: el identificador del servicio y el
/// correo, sin tokens ni tipos del SDK.
class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    String? displayName,
    // ignore: prefer_initializing_formals
  }) : _displayName = displayName;

  /// Nombre que se muestra cuando el usuario no guardó uno.
  static const String fallbackDisplayName = 'Usuario';

  /// Identificador del usuario en el servicio remoto.
  final String userId;

  /// Correo con el que se registró; el servicio puede no informarlo.
  final String? email;

  final String? _displayName;

  /// Nombre visible del usuario leído de sus metadatos, o [fallbackDisplayName]
  /// cuando falta o está en blanco.
  String get displayName {
    final name = _displayName?.trim();
    if (name == null || name.isEmpty) {
      return fallbackDisplayName;
    }
    return name;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthSession &&
          other.userId == userId &&
          other.email == email &&
          other.displayName == displayName;

  @override
  int get hashCode => Object.hash(userId, email, displayName);

  @override
  String toString() =>
      'AuthSession(userId: $userId, email: $email, displayName: $displayName)';
}
