import 'dart:async';

import 'package:agg/features/auth/domain/entities/auth_session.dart';
import 'package:agg/features/auth/domain/repositories/auth_repository.dart';
import 'package:agg/features/movements/domain/entities/movement.dart';
import 'package:agg/features/movements/domain/repositories/movement_repository.dart';

/// Sesión de prueba usada por los dobles.
const AuthSession testSession = AuthSession(
  userId: 'u1',
  email: 'ana@example.com',
);

/// Doble escrito a mano de [AuthRepository]: sin red y sin paquetes de mocking.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.session});

  /// Sesión guardada que devuelve [currentSession].
  AuthSession? session;

  /// Respuestas encoladas para [signIn]: cada elemento es una [AuthSession] o
  /// una excepción a lanzar. Cuando se vacía, devuelve [session].
  final List<Object> signInResponses = <Object>[];

  /// Respuestas encoladas para [signUp]; `null` simula que el servicio pide
  /// confirmar el correo y no devuelve sesión.
  final List<Object?> signUpResponses = <Object?>[];

  /// Excepción que lanza la próxima restauración de sesión (una sola vez).
  Object? currentSessionError;

  /// Excepción que lanza el próximo cierre de sesión (una sola vez).
  Object? signOutError;

  final List<String> emails = <String>[];
  final List<String> passwords = <String>[];
  final List<String> names = <String>[];
  int signInCalls = 0;
  int signUpCalls = 0;
  int signOutCalls = 0;
  int currentSessionCalls = 0;

  /// Cambios de sesión que el doble publica, como el servicio real.
  final StreamController<AuthSession?> _sessionChanges =
      StreamController<AuthSession?>.broadcast();

  @override
  Stream<AuthSession?> get sessionChanges => _sessionChanges.stream;

  /// Simula un cambio de sesión decidido por el servicio, por ejemplo su
  /// descarte al vencer el token de refresco.
  void emitSession(AuthSession? next) {
    session = next;
    _sessionChanges.add(next);
  }

  @override
  Future<AuthSession?> currentSession() async {
    currentSessionCalls++;
    final error = currentSessionError;
    currentSessionError = null;
    if (error != null) {
      throw error;
    }
    return session;
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    emails.add(email);
    passwords.add(password);
    if (signInResponses.isNotEmpty) {
      final next = signInResponses.removeAt(0);
      if (next is Exception) {
        throw next;
      }
      session = next as AuthSession;
      emitSession(session);
      return session!;
    }
    final current = session;
    if (current == null) {
      throw StateError('El doble no tiene sesión ni respuesta encolada.');
    }
    emitSession(current);
    return current;
  }

  @override
  Future<AuthSession?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    signUpCalls++;
    emails.add(email);
    passwords.add(password);
    names.add(name);
    if (signUpResponses.isEmpty) {
      return null;
    }
    final next = signUpResponses.removeAt(0);
    if (next is Exception) {
      throw next;
    }
    session = next as AuthSession;
    emitSession(session);
    return next;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    // El servicio descarta la sesión local antes de avisar al servidor.
    emitSession(null);
    final error = signOutError;
    signOutError = null;
    if (error != null) {
      throw error;
    }
  }
}

/// Doble de [MovementRepository] para montar la app sin tocar el dispositivo.
class FakeMovementRepository implements MovementRepository {
  final List<Movement> movements = <Movement>[];

  @override
  Future<List<Movement>> getAll() async =>
      List<Movement>.unmodifiable(movements);

  @override
  Future<void> save(Movement movement) async {
    movements.add(movement);
  }
}
