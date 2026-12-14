import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/auth/domain/failures/auth_failure.dart';
import 'package:agg/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:agg/features/auth/domain/use_cases/sign_up_use_case.dart';
import 'package:agg/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/auth_doubles.dart';

AuthViewModel buildViewModel(FakeAuthRepository repository) => AuthViewModel(
      SignInUseCase(repository),
      SignUpUseCase(repository),
      repository,
    );

void main() {
  late FakeAuthRepository repository;
  late AuthViewModel viewModel;

  setUp(() {
    repository = FakeAuthRepository();
    viewModel = buildViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  test('arranca restaurando la sesión guardada', () {
    expect(viewModel.status, AuthStatus.restoring);
    expect(viewModel.session, isNull);
  });

  test('restaura la sesión guardada y la publica como datos', () async {
    repository.session = testSession;

    await viewModel.restore();

    expect(viewModel.status, AuthStatus.signedIn);
    expect(viewModel.session, testSession);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
  });

  test('sin sesión guardada queda en estado vacío', () async {
    await viewModel.restore();

    expect(viewModel.status, AuthStatus.signedOut);
    expect(viewModel.session, isNull);
    expect(viewModel.errorMessage, isNull);
  });

  test('si la restauración falla informa el error y permite reintentar',
      () async {
    repository.currentSessionError =
        const AuthFailure('No se pudo restaurar la sesión guardada.');
    repository.session = testSession;

    await viewModel.restore();

    expect(viewModel.status, AuthStatus.signedOut);
    expect(viewModel.errorMessage, 'No se pudo restaurar la sesión guardada.');
    expect(viewModel.canRetry, isTrue);

    await viewModel.retry();

    expect(viewModel.status, AuthStatus.signedIn);
    expect(viewModel.errorMessage, isNull);
  });

  test('inicia sesión mostrando carga y luego los datos', () async {
    repository.signInResponses.add(testSession);

    final pending = viewModel.signIn(
      email: 'ana@example.com',
      password: 'secreta',
    );
    expect(viewModel.isLoading, isTrue);
    await pending;

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.status, AuthStatus.signedIn);
    expect(viewModel.session, testSession);
    expect(repository.emails, <String>['ana@example.com']);
    expect(repository.passwords, <String>['secreta']);
  });

  test('un rechazo de credenciales deja el error sin reintento automático',
      () async {
    await viewModel.restore();
    repository.signInResponses.add(
      const AuthFailure('El correo o la contraseña son incorrectos.'),
    );

    await viewModel.signIn(email: 'ana@example.com', password: 'incorrecta');

    expect(viewModel.status, AuthStatus.signedOut);
    expect(viewModel.session, isNull);
    expect(
      viewModel.errorMessage,
      'El correo o la contraseña son incorrectos.',
    );
    expect(viewModel.canRetry, isFalse);
  });

  test('un fallo de red se puede reintentar sin reescribir las credenciales',
      () async {
    await viewModel.restore();
    repository.signInResponses.addAll(<Object>[
      const AuthFailure(RemoteFailure.unreachableMessage, canRetry: true),
      testSession,
    ]);

    await viewModel.signIn(email: 'ana@example.com', password: 'secreta');

    expect(viewModel.errorMessage, RemoteFailure.unreachableMessage);
    expect(viewModel.canRetry, isTrue);
    expect(viewModel.status, AuthStatus.signedOut);

    await viewModel.retry();

    expect(viewModel.status, AuthStatus.signedIn);
    expect(viewModel.errorMessage, isNull);
    expect(repository.signInCalls, 2);
  });

  test('valida las credenciales antes de llamar al repositorio', () async {
    await viewModel.restore();

    await viewModel.signIn(email: '', password: 'secreta');

    expect(viewModel.errorMessage, 'Ingresá tu correo electrónico.');
    expect(viewModel.canRetry, isFalse);
    expect(repository.signInCalls, 0);
  });

  test('registra la cuenta y publica la sesión', () async {
    repository.signUpResponses.add(testSession);

    final pending = viewModel.signUp(
      email: 'ana@example.com',
      password: 'secreta',
      name: 'Danny',
    );
    expect(viewModel.isLoading, isTrue);
    await pending;

    expect(viewModel.status, AuthStatus.signedIn);
    expect(viewModel.session, testSession);
    expect(viewModel.errorMessage, isNull);
    expect(repository.names, <String>['Danny']);
  });

  test('el registro con confirmación pendiente avisa y no inicia sesión',
      () async {
    await viewModel.signUp(
      email: 'ana@example.com',
      password: 'secreta',
      name: 'Danny',
    );

    expect(viewModel.status, AuthStatus.signedOut);
    expect(viewModel.session, isNull);
    expect(
      viewModel.infoMessage,
      'Registramos tu cuenta. Confirmá tu correo electrónico para poder '
      'ingresar.',
    );
  });

  test('el registro de un correo ya usado muestra el error', () async {
    await viewModel.restore();
    repository.signUpResponses.add(
      const AuthFailure('Ese correo ya está registrado.'),
    );

    await viewModel.signUp(
      email: 'ana@example.com',
      password: 'secreta',
      name: 'Danny',
    );

    expect(viewModel.status, AuthStatus.signedOut);
    expect(viewModel.errorMessage, 'Ese correo ya está registrado.');
  });

  test('si el servicio descarta la sesión vuelve al estado sin sesión',
      () async {
    repository.session = testSession;
    await viewModel.restore();
    expect(viewModel.isSignedIn, isTrue);

    // El servicio descartó la sesión (token de refresco vencido o revocado).
    repository.emitSession(null);
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.status, AuthStatus.signedOut);
    expect(viewModel.session, isNull);
  });

  test('adopta una sesión publicada por el servicio', () async {
    await viewModel.restore();
    expect(viewModel.status, AuthStatus.signedOut);

    repository.emitSession(testSession);
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.status, AuthStatus.signedIn);
    expect(viewModel.session, testSession);
  });

  test('cierra la sesión y vuelve al estado vacío', () async {
    repository.session = testSession;
    await viewModel.restore();

    await viewModel.signOut();

    expect(viewModel.status, AuthStatus.signedOut);
    expect(viewModel.session, isNull);
    expect(repository.signOutCalls, 1);
  });

  test('un cierre de sesión fallido igualmente deja la sesión cerrada',
      () async {
    repository.session = testSession;
    await viewModel.restore();
    repository.signOutError =
        const AuthFailure(RemoteFailure.unreachableMessage, canRetry: true);

    await viewModel.signOut();

    expect(viewModel.status, AuthStatus.signedOut);
    expect(repository.signOutCalls, 1);
    expect(viewModel.errorMessage, RemoteFailure.unreachableMessage);
    expect(viewModel.canRetry, isTrue);
  });
}
