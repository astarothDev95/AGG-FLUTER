import 'dart:ui' show Tristate;

import 'package:agg/app.dart';
import 'package:agg/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../auth/doubles/auth_doubles.dart';
import '../../app/doubles/routing_remote_client.dart';

RoutingRemoteClient _client() => RoutingRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'e1', name: 'Comida'),
        ],
        'accounts': <Map<String, Object?>>[
          routingAccountRow(id: 'a1', name: 'Efectivo'),
        ],
        'movements': <Map<String, Object?>>[],
      },
    );

Future<void> _pumpSignedIn(
  WidgetTester tester, {
  RoutingRemoteClient? client,
}) async {
  await tester.pumpWidget(
    AggApp(
      movementRepository: FakeMovementRepository(),
      authRepository: FakeAuthRepository(session: testSession),
      remoteClient: client ?? _client(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _goTo(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'los subroutes de Más abren su pantalla, mantienen la pestaña Más '
      'seleccionada y la vuelta regresa al menú Más', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpSignedIn(tester);

    const routes = <String, ({String label, String title})>{
      'resumen': (label: 'Resumen mensual', title: 'Resumen mensual'),
      'categorias': (label: 'Categorías', title: 'Categorías'),
      'cuentas': (label: 'Cuentas', title: 'Cuentas'),
    };

    for (final entry in routes.entries) {
      await tester.tap(find.byKey(const Key('shell_tab_3')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(entry.value.label));
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(AppBar, entry.value.title),
        findsOneWidget,
        reason: entry.key,
      );
      final node = tester.getSemantics(find.byKey(const Key('shell_tab_3')));
      expect(
        node.flagsCollection.isSelected,
        Tristate.isTrue,
        reason: entry.key,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Acerca de AGG'), findsOneWidget, reason: entry.key);
    }
    semantics.dispose();
  });

  testWidgets(
      'sin sesión /mas/resumen pide ingresar y vuelve al resumen tras '
      'iniciar sesión', (tester) async {
    final auth = FakeAuthRepository()..signInResponses.add(testSession);
    await tester.pumpWidget(
      AggApp(
        movementRepository: FakeMovementRepository(),
        authRepository: auth,
        remoteClient: _client(),
      ),
    );
    await tester.pumpAndSettle();
    await _goTo(tester, '/mas/resumen');

    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Resumen mensual'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('sign_in_email_field')),
      'ana@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('sign_in_password_field')),
      'secreta',
    );
    await tester.tap(find.byKey(const Key('sign_in_button')));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Resumen mensual'), findsOneWidget);
  });
}
