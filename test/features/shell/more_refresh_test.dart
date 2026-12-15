import 'package:agg/app.dart';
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

Future<void> _goTo(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);
  await tester.pumpAndSettle();
}

Future<void> _createExpense(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Nueva transacción'));
  await tester.pumpAndSettle();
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
}

void main() {
  testWidgets(
      'las pantallas de Más se recargan al volver a seleccionar la pestaña',
      (tester) async {
    final now = DateTime.now();
    final client = _client();
    await _pumpSignedIn(tester, client);
    await _goTo(tester, '/mas/resumen');

    final summarySelects = client.selectCounts['movements'] ?? 0;
    final categorySelects = client.selectCounts['categories'] ?? 0;
    final accountSelects = client.selectCounts['accounts'] ?? 0;

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    client.rows['movements'] = <Map<String, Object?>>[
      routingMovementRow(
        id: 'm1',
        categoryId: 'e1',
        type: 'expense',
        amount: '75.00',
        date: DateTime(now.year, now.month, 2),
      ),
    ];
    client.rows['categories'] = <Map<String, Object?>>[
      ...client.rows['categories']!,
      routingCategoryRow(
        id: 'e2',
        name: 'Transporte',
        iconKey: 'TRANSPORT',
        isDefault: false,
      ),
    ];
    client.rows['accounts'] = <Map<String, Object?>>[
      ...client.rows['accounts']!,
      routingAccountRow(id: 'a2', name: 'Tarjeta'),
    ];

    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    expect(find.text(r'$75.00'), findsWidgets);
    expect(client.selectCounts['movements'] ?? 0, greaterThan(summarySelects));

    await _goTo(tester, '/mas/categorias');
    expect(find.text('Transporte'), findsOneWidget);
    expect(client.selectCounts['categories'] ?? 0, greaterThan(categorySelects));

    await _goTo(tester, '/mas/cuentas');
    expect(find.text('Tarjeta'), findsOneWidget);
    expect(client.selectCounts['accounts'] ?? 0, greaterThan(accountSelects));

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    client.rows['accounts'] = <Map<String, Object?>>[
      ...client.rows['accounts']!,
      routingAccountRow(id: 'a3', name: 'Ahorro'),
    ];
    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    expect(find.text('Ahorro'), findsOneWidget);
  });

  testWidgets(
      'guardar una transacción recarga el Resumen mensual con la señal '
      'compartida', (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);
    await _goTo(tester, '/mas/resumen');
    expect(
      find.text('No hay movimientos registrados en este mes.'),
      findsOneWidget,
    );
    final selectsBefore = client.selectCounts['movements'] ?? 0;

    await _createExpense(tester);

    expect(find.widgetWithText(AppBar, 'Resumen mensual'), findsOneWidget);
    expect(find.text(r'$120.50'), findsWidgets);
    expect(client.selectCounts['movements'] ?? 0, greaterThan(selectsBefore));
  });
}
