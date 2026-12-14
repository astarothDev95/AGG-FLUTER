import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/remote/remote_failure.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/failures/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';

/// Implementación de [AuthRepository] sobre el SDK oficial de Supabase (S2, S6).
///
/// Es el único lugar de la autenticación que conoce el SDK: traduce sus errores
/// a [AuthFailure] con el texto para el usuario, así que la presentación nunca
/// ve un tipo ni un mensaje del servicio.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  /// Mensajes para el usuario: el servicio responde en inglés.
  static const String invalidCredentialsMessage =
      'El correo o la contraseña son incorrectos.';
  static const String emailAlreadyRegisteredMessage =
      'Ese correo ya está registrado.';
  static const String emailNotConfirmedMessage =
      'Confirmá tu correo electrónico antes de ingresar.';
  static const String weakPasswordMessage =
      'La contraseña es demasiado débil. Usá al menos 6 caracteres.';
  static const String rateLimitMessage =
      'Demasiados intentos seguidos. Esperá un momento e intentá de nuevo.';
  static const String emailInvalidMessage =
      'Ingresá un correo electrónico válido.';
  static const String genericMessage =
      'No se pudo completar la operación. Intentá de nuevo.';

  final SupabaseClient _client;

  @override
  Stream<AuthSession?> get sessionChanges =>
      _client.auth.onAuthStateChange
          // La sesión inicial puede ser una guardada todavía sin confirmar; la
          // restauración la valida con `currentSession()`.
          .where((state) => state.event != AuthChangeEvent.initialSession)
          .map((state) {
        // Cada evento informa la sesión vigente: la nueva, la renovada o nula
        // cuando el servicio la descartó (token de refresco vencido o revocado).
        final session = state.session;
        return session == null ? null : _toSession(session);
      });

  @override
  Future<AuthSession?> currentSession() async {
    final Session? session;
    try {
      // Confirma la sesión guardada: si el token de acceso venció, el SDK lo
      // renueva antes de devolverla. Un refresco rechazado descarta la sesión;
      // un fallo de red la conserva para poder reintentar.
      session = await _client.auth.getSession();
    } on AuthRetryableFetchException {
      throw const AuthFailure(RemoteFailure.unreachableMessage, canRetry: true);
    } on AuthException {
      return null;
    } catch (_) {
      throw const AuthFailure(RemoteFailure.unreachableMessage, canRetry: true);
    }
    if (session == null) {
      return null;
    }
    final expiresAt = session.expiresAt;
    if (expiresAt != null &&
        !DateTime.fromMillisecondsSinceEpoch(expiresAt * 1000)
            .isAfter(DateTime.now())) {
      // Una sesión vencida sin token de refresco posible no es válida.
      return null;
    }
    return _toSession(session);
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final AuthResponse response;
    try {
      response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (error) {
      throw _failure(error);
    } catch (_) {
      throw const AuthFailure(RemoteFailure.unreachableMessage, canRetry: true);
    }
    final session = response.session;
    if (session == null) {
      throw const AuthFailure(genericMessage, canRetry: true);
    }
    return _toSession(session);
  }

  @override
  Future<AuthSession?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final AuthResponse response;
    try {
      response = await _client.auth.signUp(
        email: email,
        password: password,
        data: <String, Object?>{'display_name': name.trim()},
      );
    } on AuthException catch (error) {
      throw _failure(error);
    } catch (_) {
      throw const AuthFailure(RemoteFailure.unreachableMessage, canRetry: true);
    }
    // Sin sesión: el servicio envió el correo de confirmación y el ingreso
    // queda pendiente hasta que el usuario lo confirme.
    final session = response.session;
    return session == null ? null : _toSession(session);
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (error) {
      throw _failure(error);
    } catch (_) {
      throw const AuthFailure(RemoteFailure.unreachableMessage, canRetry: true);
    }
  }

  static AuthSession _toSession(Session session) {
    final rawName = session.user.userMetadata?['display_name'];
    return AuthSession(
      userId: session.user.id,
      email: session.user.email,
      displayName: rawName is String ? rawName : null,
    );
  }

  /// Traduce el error del SDK al mensaje en español y a si se puede reintentar.
  static AuthFailure _failure(AuthException error) {
    if (error is AuthRetryableFetchException) {
      return const AuthFailure(RemoteFailure.unreachableMessage, canRetry: true);
    }
    switch (error.code) {
      case 'invalid_credentials':
      case 'invalid_grant':
        return const AuthFailure(invalidCredentialsMessage);
      case 'user_already_exists':
      case 'email_exists':
        return const AuthFailure(emailAlreadyRegisteredMessage);
      case 'email_not_confirmed':
        return const AuthFailure(emailNotConfirmedMessage);
      case 'weak_password':
        return const AuthFailure(weakPasswordMessage);
      case 'over_request_rate_limit':
      case 'over_email_send_rate_limit':
        return const AuthFailure(rateLimitMessage, canRetry: true);
      case 'email_address_invalid':
      case 'validation_failed':
        return const AuthFailure(emailInvalidMessage);
    }
    return const AuthFailure(genericMessage);
  }
}
