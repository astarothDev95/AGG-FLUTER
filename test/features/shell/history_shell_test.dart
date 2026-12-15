import 'package:agg/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/doubles/auth_doubles.dart';
import '../../app/doubles/routing_remote_client.dart';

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

RoutingRemoteClient _client() => RoutingRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'e1', name: 'Comida'),
        ],
        'accounts': <Map<String, Object?>>[
          routingAccountRow(id: 'a1', name: 'Efectivo'),
        ],
        'movements': <Map<String, Object?>>[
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

void main() {
  testWidgets(
      'la pestaña Historial carga los movimientos remotos, edita y confirma '
      'el borrado recargando Inicio', (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
    expect(find.text('Aguinaldo'), findsOneWidget);
    expect(find.text('Efectivo'), findsOneWidget);
    expect(find.text(r'- $2,500.75'), findsOneWidget);

    final selectsBeforeEdit = client.selectCounts['movements'] ?? 0;
    await tester.tap(find.byKey(const Key('history_row_m9')));
    await tester.pumpAndSettle();
    expect(find.text('Editar transacción'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('transaction_amount_field')),
      '10',
    );
    await tester.ensureVisible(
      find.byKey(const Key('transaction_save_button')),
    );
    await tester.tap(find.byKey(const Key('transaction_save_button')));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
    expect(find.text(r'- $10.00'), findsOneWidget);
    expect(client.rows['movements']!.single['amount'], '10.00');
    expect(
      client.selectCounts['movements'] ?? 0,
      greaterThan(selectsBeforeEdit),
    );

    final selectsBeforeDelete = client.selectCounts['movements'] ?? 0;
    await tester.tap(find.byKey(const Key('history_actions_m9')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m9')), findsNothing);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(client.rows['movements'], isEmpty);
    expect(find.byKey(const Key('history_row_m9')), findsNothing);
    expect(
      client.selectCounts['movements'] ?? 0,
      greaterThan(selectsBeforeDelete),
    );
  });

  testWidgets(
      'cambiar de pestaña con una eliminación pendiente la confirma en remoto',
      (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history_actions_m9')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m9')), findsNothing);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(client.rows['movements'], isEmpty);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m9')), findsNothing);
  });
}
