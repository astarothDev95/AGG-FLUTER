import 'package:agg/app.dart';
import 'package:agg/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/doubles/auth_doubles.dart';
import 'doubles/routing_remote_client.dart';

RoutingRemoteClient _client({bool withMovement = false}) => RoutingRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'e1', name: 'Comida'),
          routingCategoryRow(
            id: 'i1',
            name: 'Sueldo',
            type: 'income',
            iconKey: 'SALARY',
          ),
        ],
        'accounts': <Map<String, Object?>>[
          routingAccountRow(id: 'a1', name: 'Efectivo'),
        ],
        'movements': <Map<String, Object?>>[
          if (withMovement)
            routingMovementRow(
              id: 'm9',
              categoryId: 'e1',
              type: 'expense',
              amount: '2500.75',
              description: 'Aguinaldo',
              date: DateTime(2026, 4, 17),
            ),
        ],
      },
    );

Future<void> _pumpSignedIn(
  WidgetTester tester,
  RoutingRemoteClient client,
) async {
  await tester.pumpWidget(
    AggApp(
      authRepository: FakeAuthRepository(session: testSession),
      remoteClient: client,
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
      'el + central abre el formulario remoto «Nueva transacción» y al '
      'guardar vuelve con true y recarga el inicio', (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await tester.tap(find.bySemanticsLabel('Nueva transacción'));
    await tester.pumpAndSettle();

    expect(find.text('Nueva transacción'), findsOneWidget);
    expect(find.text('Nuevo movimiento'), findsNothing);

    final selectsAfterOpen = client.selectCounts['movements'] ?? 0;

    await tester.enterText(
      find.byKey(const Key('transaction_amount_field')),
      '120,50',
    );
    await tester.tap(find.byKey(const Key('transaction_quick_category_e1')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('transaction_account_dropdown')),
    );
    await tester.tap(find.byKey(const Key('transaction_account_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Efectivo').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('transaction_save_button')),
    );
    await tester.tap(find.byKey(const Key('transaction_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Hola, Usuario 👋'), findsOneWidget);
    expect(
      client.selectCounts['movements'] ?? 0,
      greaterThan(selectsAfterOpen),
    );
    expect(client.rows['movements'], hasLength(1));
    expect(client.rows['movements']!.single['amount'], '120.50');
  });

  testWidgets('la ruta heredada /registrar abre el formulario remoto',
      (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await _goTo(tester, '/registrar');

    expect(find.text('Nueva transacción'), findsOneWidget);
    expect(find.text('Nuevo movimiento'), findsNothing);
  });

  testWidgets('la ruta heredada /movimientos redirige al historial remoto',
      (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await _goTo(tester, '/movimientos');

    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
    expect(find.text('Todavía no hay transacciones.'), findsOneWidget);
  });

  testWidgets('la ruta /transaccion/:id edita el movimiento por id',
      (tester) async {
    final client = _client(withMovement: true);
    await _pumpSignedIn(tester, client);

    await _goTo(tester, '/transaccion/m9');

    expect(find.text('Editar transacción'), findsOneWidget);
    expect(find.text('2500.75'), findsOneWidget);
    expect(find.text('Aguinaldo'), findsOneWidget);
  });

  testWidgets(
      'sin sesión /transaccion pide ingresar y vuelve al formulario tras '
      'iniciar sesión', (tester) async {
    final auth = FakeAuthRepository()..signInResponses.add(testSession);
    await tester.pumpWidget(
      AggApp(
        authRepository: auth,
        remoteClient: _client(),
      ),
    );
    await tester.pumpAndSettle();
    await _goTo(tester, '/transaccion');

    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Nueva transacción'), findsNothing);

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

    expect(find.text('Nueva transacción'), findsOneWidget);
  });
}
