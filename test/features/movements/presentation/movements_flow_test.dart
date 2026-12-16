import 'package:agg/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/doubles/routing_remote_client.dart';
import '../../auth/doubles/auth_doubles.dart';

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

Future<void> pumpApp(WidgetTester tester, RoutingRemoteClient client) async {
  await tester.pumpWidget(
    AggApp(
      authRepository: FakeAuthRepository(session: testSession),
      remoteClient: client,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> createMovement(
  WidgetTester tester, {
  String amount = '1500,50',
}) async {
  await tester.tap(find.bySemanticsLabel('Nueva transacción'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('transaction_amount_field')),
    amount,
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
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
      'registra un movimiento remoto y no guarda datos de negocio en las '
      'preferencias', (tester) async {
    final client = _client();
    await pumpApp(tester, client);

    await createMovement(tester);

    expect(find.text('Hola, Usuario 👋'), findsOneWidget);
    expect(client.rows['movements'], hasLength(1));
    expect(client.rows['movements']!.single['amount'], '1500.50');

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getKeys(),
      isEmpty,
      reason: 'Las preferencias no deben guardar datos de negocio (S13).',
    );
  });

  testWidgets('el movimiento registrado sigue disponible al reabrir la app',
      (tester) async {
    final client = _client();
    await pumpApp(tester, client);
    await createMovement(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await pumpApp(tester, client);
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.text(r'- $1,500.50'), findsOneWidget);
  });
}
