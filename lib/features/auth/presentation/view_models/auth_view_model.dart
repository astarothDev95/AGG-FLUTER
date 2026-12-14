import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/failures/auth_failure.dart';
import '../../domain/failures/invalid_auth_input_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/use_cases/sign_in_use_case.dart';
import '../../domain/use_cases/sign_up_use_case.dart';

/// Estado de la autenticación (MVVM, S5).
enum AuthStatus {
  /// Todavía se está leyendo la sesión guardada; el ruteo no decide.
  restoring,

  /// No hay sesión: las rutas protegidas redirigen al inicio de sesión.
  signedOut,

  /// Hay sesión válida.
  signedIn,
}

/// Estado de la autenticación con sus acciones (MVVM, S5).
///
/// No hace solicitudes remotas: habla con los casos de uso y con el contrato del
/// repositorio. Expone carga, datos (la sesión), vacío (sin sesión) y error con
/// una acción de reintento.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._signIn, this._signUp, this._repository) {
    // El servicio también decide la sesión: cuando la descarta (token de
    // refresco vencido) o la renueva, el ruteo vuelve a evaluar las rutas
    // protegidas sin esperar a una acción del usuario (S2).
    _sessionChanges = _repository.sessionChanges.listen(
      _applySession,
      onError: (_) {
        // Un fallo del flujo no cambia el estado: la acción en curso informa su
        // propio error con la opción de reintentar.
      },
    );
  }

  /// Aviso cuando el registro quedó pendiente de confirmar el correo.
  static const String pendingConfirmationMessage =
      'Registramos tu cuenta. Confirmá tu correo electrónico para poder '
      'ingresar.';

  /// Error al leer la sesión guardada en el almacenamiento seguro.
  static const String restoreErrorMessage =
      'No se pudo restaurar la sesión guardada.';

  /// Error al cerrar sesión.
  static const String signOutErrorMessage =
      'No se pudo cerrar la sesión. Intentá de nuevo.';

  static const String unexpectedErrorMessage =
      'No se pudo completar la operación. Intentá de nuevo.';

  final SignInUseCase _signIn;
  final SignUpUseCase _signUp;
  final AuthRepository _repository;

  late final StreamSubscription<AuthSession?> _sessionChanges;

  AuthStatus _status = AuthStatus.restoring;
  AuthSession? _session;
  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;
  bool _canRetry = false;
  Future<void> Function()? _lastAttempt;
  bool _isDisposed = false;

  AuthStatus get status => _status;

  AuthSession? get session => _session;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  /// Aviso que no es un error, por ejemplo la confirmación pendiente del correo.
  String? get infoMessage => _infoMessage;

  /// `true` si reintentar la última acción puede funcionar.
  bool get canRetry => _canRetry;

  bool get isSignedIn => _status == AuthStatus.signedIn;

  bool get isRestoring => _status == AuthStatus.restoring;

  /// Restaura la sesión guardada en el almacenamiento seguro.
  Future<void> restore() => _run(
        () async {
          try {
            _session = await _repository.currentSession();
          } catch (_) {
            _session = null;
            _status = AuthStatus.signedOut;
            rethrow;
          }
          _status = _session == null ? AuthStatus.signedOut : AuthStatus.signedIn;
        },
        fallbackMessage: restoreErrorMessage,
        forceRetry: true,
      );

  /// Inicia sesión con [email] y [password].
  Future<void> signIn({required String email, required String password}) =>
      _run(
        () async {
          _session = await _signIn(email: email, password: password);
          _status = AuthStatus.signedIn;
        },
        fallbackMessage: unexpectedErrorMessage,
      );

  /// Registra la cuenta con [email], [password] y [name].
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) =>
      _run(
        () async {
          final session = await _signUp(
            email: email,
            password: password,
            name: name,
          );
          if (session == null) {
            _session = null;
            _status = AuthStatus.signedOut;
            _infoMessage = pendingConfirmationMessage;
            return;
          }
          _session = session;
          _status = AuthStatus.signedIn;
        },
        fallbackMessage: unexpectedErrorMessage,
      );

  /// Cierra la sesión.
  Future<void> signOut() => _run(
        () async {
          try {
            await _repository.signOut();
          } finally {
            // El SDK descarta la sesión local antes de avisar al servicio, así
            // que también queda cerrada si la llamada remota falla.
            _session = null;
            _status = AuthStatus.signedOut;
          }
        },
        fallbackMessage: signOutErrorMessage,
      );

  /// Repite la última acción fallida con los mismos datos.
  Future<void> retry() async {
    final attempt = _lastAttempt;
    if (attempt == null) {
      return;
    }
    await attempt();
  }

  /// Publica la sesión vigente según el servicio.
  void _applySession(AuthSession? session) {
    _session = session;
    _status = session == null ? AuthStatus.signedOut : AuthStatus.signedIn;
    _notify();
  }

  Future<void> _run(
    Future<void> Function() action, {
    required String fallbackMessage,
    bool forceRetry = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _infoMessage = null;
    _canRetry = false;
    _lastAttempt = () => _run(
          action,
          fallbackMessage: fallbackMessage,
          forceRetry: forceRetry,
        );
    _notify();

    try {
      await action();
    } on InvalidAuthInputException catch (error) {
      _errorMessage = error.message;
    } on AuthFailure catch (error) {
      _errorMessage = error.message;
      _canRetry = forceRetry || error.canRetry;
    } catch (_) {
      _errorMessage = fallbackMessage;
      _canRetry = forceRetry;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_sessionChanges.cancel());
    super.dispose();
  }

  void _notify() {
    if (_isDisposed) {
      return;
    }
    notifyListeners();
  }
}
