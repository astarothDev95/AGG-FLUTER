import '../failures/invalid_auth_input_exception.dart';

/// Reglas de correo y contraseña compartidas por registro e inicio de sesión.
class AuthCredentialsRules {
  /// Longitud mínima de una contraseña nueva; es la que exige el servicio.
  static const int minPasswordLength = 6;

  /// Longitud máxima del nombre que se pide al registrarse.
  static const int maxDisplayNameLength = 60;

  /// Correo con texto antes y después de una arroba y un punto en el dominio.
  static final RegExp _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Devuelve el correo normalizado o lanza si no es válido.
  static String requireEmail(String value) {
    final email = value.trim();
    if (email.isEmpty) {
      throw const InvalidAuthInputException('Ingresá tu correo electrónico.');
    }
    if (!_emailShape.hasMatch(email)) {
      throw const InvalidAuthInputException(
        'Ingresá un correo electrónico válido.',
      );
    }
    return email;
  }

  /// Devuelve el nombre normalizado o lanza si falta o es demasiado largo.
  static String requireDisplayName(String value) {
    final name = value.trim();
    if (name.isEmpty) {
      throw const InvalidAuthInputException('Ingresá tu nombre.');
    }
    if (name.length > maxDisplayNameLength) {
      throw const InvalidAuthInputException(
        'El nombre no puede superar los 60 caracteres.',
      );
    }
    return name;
  }

  /// Devuelve la contraseña tal como se escribió (los espacios son parte de
  /// ella) o lanza si falta o es demasiado corta.
  static String requirePassword(String value) {
    if (value.trim().isEmpty) {
      throw const InvalidAuthInputException('Ingresá tu contraseña.');
    }
    if (value.length < minPasswordLength) {
      throw const InvalidAuthInputException(
        'La contraseña debe tener al menos 6 caracteres.',
      );
    }
    return value;
  }
}
