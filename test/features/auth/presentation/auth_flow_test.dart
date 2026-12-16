import 'package:agg/app.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/auth/domain/entities/auth_session.dart';
import 'package:agg/features/auth/domain/failures/auth_failure.dart';
import 'package:agg/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../home/doubles/home_doubles.dart';
import '../doubles/auth_doubles.dart';

const Key _signInEmailField = Key('sign_in_email_field');
const Key _signInPasswordField = Key('sign_in_password_field');
const Key _signInButton = Key('sign_in_button');
const Key _goToSignUpButton = Key('go_to_sign_up_button');
const Key _signUpNameField = Key('sign_up_name_field');
const Key _signUpEmailField = Key('sign_up_email_field');
const Key _signUpPasswordField = Key('sign_up_password_field');
const Key _signUpButton = Key('sign_up_button');
const Key _retryButton = Key('auth_retry_button');
const Key _signOutButton = Key('sign_out_button');

Future<void> pumpApp(WidgetTester tester, FakeAuthRepository auth) async {
  await tester.pumpWidget(
    AggApp(
      authRepository: auth,
      remoteClient: FakeRemoteClient(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> goTo(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(SignInPage))).go(location);
  await tester.pumpAndSettle();
}

Future<void> signIn(
  WidgetTester tester, {
  String email = 'ana@example.com',
  String password = 'secreta',
}) async {
  await tester.enterText(find.byKey(_signInEmailField), email);
  await tester.enterText(find.byKey(_signInPasswordField), password);
  await tester.tap(find.byKey(_signInButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('una ruta protegida sin sesión termina en el inicio de sesión',
      (tester) async {
    await pumpApp(tester, FakeAuthRepository());

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);

    await goTo(tester, '/movimientos');

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);
  });

  testWidgets('después de iniciar sesión vuelve a la ruta pedida',
      (tester) async {
    final auth = FakeAuthRepository()..signInResponses.add(testSession);
    await pumpApp(tester, auth);
    await goTo(tester, '/movimientos');

    await signIn(tester);

    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsNothing);
    expect(auth.signInCalls, 1);
  });

  testWidgets('muestra el error cuando el servicio rechaza las credenciales',
      (tester) async {
    final auth = FakeAuthRepository()
      ..signInResponses.add(
        const AuthFailure('El correo o la contraseña son incorrectos.'),
      );
    await pumpApp(tester, auth);

    await signIn(tester, password: 'incorrecta');

    expect(
      find.text('El correo o la contraseña son incorrectos.'),
      findsOneWidget,
    );
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.byKey(_retryButton), findsNothing);
  });

  testWidgets('ofrece reintentar cuando falla la red', (tester) async {
    final auth = FakeAuthRepository()
      ..signInResponses.addAll(<Object>[
        const AuthFailure(RemoteFailure.unreachableMessage, canRetry: true),
        testSession,
      ]);
    await pumpApp(tester, auth);

    await signIn(tester);

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);

    await tester.tap(find.byKey(_retryButton));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsOneWidget);
    expect(auth.signInCalls, 2);
  });

  testWidgets('valida el correo antes de llamar al servicio', (tester) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth);

    await signIn(tester, email: '  ');

    expect(find.text('Ingresá tu correo electrónico.'), findsOneWidget);
    expect(auth.signInCalls, 0);
  });

  testWidgets('registra la cuenta y entra a la app', (tester) async {
    final auth = FakeAuthRepository()..signUpResponses.add(testSession);
    await pumpApp(tester, auth);

    await tester.tap(find.byKey(_goToSignUpButton));
    await tester.pumpAndSettle();
    expect(find.text('Registro'), findsOneWidget);

    await tester.enterText(find.byKey(_signUpNameField), 'Danny');
    await tester.enterText(find.byKey(_signUpEmailField), 'ana@example.com');
    await tester.enterText(find.byKey(_signUpPasswordField), 'secreta');
    await tester.tap(find.byKey(_signUpButton));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsOneWidget);
    expect(auth.signUpCalls, 1);
    expect(auth.names, <String>['Danny']);
  });

  testWidgets('el registro pide el nombre y saluda con el nombre recortado',
      (tester) async {
    final auth = FakeAuthRepository()
      ..signUpResponses.add(
        const AuthSession(
          userId: 'u1',
          email: 'ana@example.com',
          displayName: 'Danny',
        ),
      );
    await pumpApp(tester, auth);

    await tester.tap(find.byKey(_goToSignUpButton));
    await tester.pumpAndSettle();
    expect(find.text('Nombre'), findsOneWidget);
    expect(find.byKey(_signUpNameField), findsOneWidget);

    await tester.enterText(find.byKey(_signUpNameField), '  Danny  ');
    await tester.enterText(find.byKey(_signUpEmailField), 'ana@example.com');
    await tester.enterText(find.byKey(_signUpPasswordField), 'secreta');
    await tester.tap(find.byKey(_signUpButton));
    await tester.pumpAndSettle();

    expect(auth.names, <String>['Danny']);
    expect(find.text('Hola, Danny 👋'), findsOneWidget);
    expect(find.textContaining('ana@example.com'), findsNothing);
  });

  testWidgets('rechaza un nombre vacío antes de registrar', (tester) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth);

    await tester.tap(find.byKey(_goToSignUpButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(_signUpNameField), '   ');
    await tester.enterText(find.byKey(_signUpEmailField), 'ana@example.com');
    await tester.enterText(find.byKey(_signUpPasswordField), 'secreta');
    await tester.tap(find.byKey(_signUpButton));
    await tester.pumpAndSettle();

    expect(find.text('Ingresá tu nombre.'), findsOneWidget);
    expect(auth.names, isEmpty);
    expect(auth.signUpCalls, 0);
  });

  testWidgets('rechaza un nombre demasiado largo antes de registrar',
      (tester) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth);

    await tester.tap(find.byKey(_goToSignUpButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(_signUpNameField), 'a' * 61);
    await tester.enterText(find.byKey(_signUpEmailField), 'ana@example.com');
    await tester.enterText(find.byKey(_signUpPasswordField), 'secreta');
    await tester.tap(find.byKey(_signUpButton));
    await tester.pumpAndSettle();

    expect(
      find.text('El nombre no puede superar los 60 caracteres.'),
      findsOneWidget,
    );
    expect(auth.names, isEmpty);
    expect(auth.signUpCalls, 0);
  });

  testWidgets('acepta un nombre con acentos y emoji', (tester) async {
    final auth = FakeAuthRepository()
      ..signUpResponses.add(
        const AuthSession(
          userId: 'u1',
          email: 'ana@example.com',
          displayName: 'Ana María 😀',
        ),
      );
    await pumpApp(tester, auth);

    await tester.tap(find.byKey(_goToSignUpButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(_signUpNameField), '  Ana María 😀 ');
    await tester.enterText(find.byKey(_signUpEmailField), 'ana@example.com');
    await tester.enterText(find.byKey(_signUpPasswordField), 'secreta');
    await tester.tap(find.byKey(_signUpButton));
    await tester.pumpAndSettle();

    expect(auth.names, <String>['Ana María 😀']);
    expect(find.text('Hola, Ana María 😀 👋'), findsOneWidget);
  });

  testWidgets('una sesión restaurada sin nombre saluda Usuario',
      (tester) async {
    final auth = FakeAuthRepository(session: testSession);
    await pumpApp(tester, auth);

    expect(find.text('Hola, Usuario 👋'), findsOneWidget);
    expect(find.textContaining('ana@example.com'), findsNothing);
  });

  testWidgets('avisa cuando el registro queda pendiente de confirmación',
      (tester) async {
    await pumpApp(tester, FakeAuthRepository());

    await tester.tap(find.byKey(_goToSignUpButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(_signUpNameField), 'Danny');
    await tester.enterText(find.byKey(_signUpEmailField), 'ana@example.com');
    await tester.enterText(find.byKey(_signUpPasswordField), 'secreta');
    await tester.tap(find.byKey(_signUpButton));
    await tester.pumpAndSettle();

    expect(find.text('Registro'), findsOneWidget);
    expect(
      find.text('Registramos tu cuenta. Confirmá tu correo electrónico para '
          'poder ingresar.'),
      findsOneWidget,
    );
  });

  testWidgets('exige una contraseña de al menos seis caracteres al registrarse',
      (tester) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth);

    await tester.tap(find.byKey(_goToSignUpButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(_signUpNameField), 'Danny');
    await tester.enterText(find.byKey(_signUpEmailField), 'ana@example.com');
    await tester.enterText(find.byKey(_signUpPasswordField), '123');
    await tester.tap(find.byKey(_signUpButton));
    await tester.pumpAndSettle();

    expect(
      find.text('La contraseña debe tener al menos 6 caracteres.'),
      findsOneWidget,
    );
    expect(auth.signUpCalls, 0);
  });

  testWidgets('si el servicio vence la sesión vuelve al inicio de sesión',
      (tester) async {
    final auth = FakeAuthRepository(session: testSession);
    await pumpApp(tester, auth);
    expect(find.text('Inicio'), findsOneWidget);

    // El servicio descartó la sesión mientras la app estaba abierta.
    auth.emitSession(null);
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);
  });

  testWidgets('cierra la sesión y vuelve al inicio de sesión', (tester) async {
    final auth = FakeAuthRepository(session: testSession);
    await pumpApp(tester, auth);

    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Hola, Usuario 👋'), findsOneWidget);

    // T5 cambió el lugar del cierre de sesión: vive en la pestaña «Más».
    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(_signOutButton));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(auth.signOutCalls, 1);
  });
}
