import 'package:agg/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
  WidgetTester tester,
  RoutingRemoteClient client,
) async {
  await tester.pumpWidget(
    AggApp(
      movementRepository: FakeMovementRepository(),
      authRepository: FakeAuthRepository(session: testSession),
      remoteClient: client,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _createMovement(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Nueva transacción'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('transaction_amount_field')),
    '120,50',
  );
  await tester.tap(find.byKey(const Key('transaction_quick_category_e1')));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('transaction_description_field')),
    'Compra nueva',
  );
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
}

void main() {
  testWidgets(
      'crear un movimiento y cambiar a Historial muestra la fila nueva sin '
      'reiniciar', (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await _createMovement(tester);
    expect(find.text('Hola, Usuario 👋'), findsOneWidget);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.text('Compra nueva'), findsOneWidget);
    expect(find.text(r'- $120.50'), findsOneWidget);
  });

  testWidgets(
      'volver a Historial tras crear recarga la lista ya existente sin '
      'mostrar la carga de pantalla completa', (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    expect(find.text('Todavía no hay transacciones.'), findsOneWidget);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    await _createMovement(tester);

    final selectsBefore = client.selectCounts['movements'] ?? 0;
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(client.selectCounts['movements'] ?? 0, greaterThan(selectsBefore));
    expect(find.text('Compra nueva'), findsOneWidget);
  });
}
