import 'package:agg/app.dart';
import 'package:agg/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../auth/doubles/auth_doubles.dart';
import '../home/doubles/home_doubles.dart';

const Key _emailField = Key('sign_in_email_field');
const Key _passwordField = Key('sign_in_password_field');
const Key _signInButton = Key('sign_in_button');

Future<void> _pumpSignedIn(
  WidgetTester tester,
  FakeAuthRepository auth,
) async {
  await tester.pumpWidget(
    AggApp(
      movementRepository: FakeMovementRepository(),
      authRepository: auth,
      remoteClient: FakeRemoteClient(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpSignedOut(
  WidgetTester tester,
  FakeAuthRepository auth,
) async {
  await tester.pumpWidget(
    AggApp(
      movementRepository: FakeMovementRepository(),
      authRepository: auth,
      remoteClient: FakeRemoteClient(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _goTo(WidgetTester tester, String location) async {
  final context = tester.element(
    find.byType(Scaffold).first,
  );
  GoRouter.of(context).go(location);
  await tester.pumpAndSettle();
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byKey(_emailField), 'ana@example.com');
  await tester.enterText(find.byKey(_passwordField), 'secreta');
  await tester.tap(find.byKey(_signInButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('la barra inferior muestra las cuatro pestañas en orden',
      (tester) async {
    await _pumpSignedIn(tester, FakeAuthRepository(session: testSession));

    final labels = <String>['Inicio', 'Historial', 'Presupuesto', 'Más'];
    for (final label in labels) {
      expect(find.text(label), findsOneWidget, reason: label);
    }

    final xs = labels.map((label) => tester.getTopLeft(find.text(label)).dx);
    final list = xs.toList();
    for (var i = 1; i < list.length; i++) {
      expect(list[i], greaterThan(list[i - 1]), reason: 'orden de $i');
    }
  });

  testWidgets(
      'el botón central no muestra texto debajo y expone la etiqueta de '
      'accesibilidad', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpSignedIn(tester, FakeAuthRepository(session: testSession));

    expect(find.bySemanticsLabel('Nueva transacción'), findsOneWidget);
    expect(find.text('Nueva transacción'), findsNothing);
    expect(find.text('Registrar movimiento'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Nueva transacción'));
    await tester.pumpAndSettle();
    expect(find.text('Nueva transacción'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('las pestañas cambian de sección y conservan su estado',
      (tester) async {
    await _pumpSignedIn(tester, FakeAuthRepository(session: testSession));

    await tester.tap(find.text('Presupuesto'));
    await tester.pumpAndSettle();
    expect(find.text('Esta sección se está construyendo.'), findsOneWidget);

    // Ir al formulario y volver no cambia la pestaña seleccionada.
    await tester.tap(find.bySemanticsLabel('Nueva transacción'));
    await tester.pumpAndSettle();
    expect(find.text('Nueva transacción'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Esta sección se está construyendo.'), findsOneWidget);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
    expect(find.text('Todavía no hay transacciones.'), findsOneWidget);

    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    expect(find.text('Cerrar sesión'), findsOneWidget);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Usuario 👋'), findsOneWidget);
  });

  testWidgets('el ícono de perfil del inicio abre la pestaña Más',
      (tester) async {
    await _pumpSignedIn(tester, FakeAuthRepository(session: testSession));

    await tester.tap(find.byKey(const Key('home_profile_button')));
    await tester.pumpAndSettle();

    expect(find.text('Cerrar sesión'), findsOneWidget);
    expect(find.text('Esta sección se está construyendo.'), findsNothing);
  });

  testWidgets(
      'sin sesión toda ruta del shell pide ingresar y vuelve al destino '
      'pedido', (tester) async {
    final routes = <String, String>{
      '/inicio': 'Hola, Usuario 👋',
      '/historial': 'Todavía no hay transacciones.',
      '/presupuesto': 'Esta sección se está construyendo.',
      '/mas': 'Cerrar sesión',
    };

    for (final entry in routes.entries) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final auth = FakeAuthRepository()
        ..signInResponses.add(testSession);
      await _pumpSignedOut(tester, auth);
      await _goTo(tester, entry.key);

      expect(find.byType(SignInPage), findsOneWidget, reason: entry.key);
      expect(find.text('Iniciar sesión'), findsOneWidget);

      await _signIn(tester);

      expect(find.byType(SignInPage), findsNothing, reason: entry.key);
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
    }
  });

  testWidgets('cerrar sesión desde Más vuelve al ingreso y bloquea las rutas',
      (tester) async {
    final auth = FakeAuthRepository(session: testSession);
    await _pumpSignedIn(tester, auth);

    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(auth.signOutCalls, 1);

    await _goTo(tester, '/presupuesto');
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Esta sección se está construyendo.'), findsNothing);
  });

  testWidgets('la ruta raíz con sesión abre Inicio', (tester) async {
    await _pumpSignedIn(tester, FakeAuthRepository(session: testSession));
    await _goTo(tester, '/');

    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Hola, Usuario 👋'), findsOneWidget);
  });
}
