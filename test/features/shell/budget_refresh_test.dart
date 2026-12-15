import 'package:agg/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/doubles/auth_doubles.dart';
import '../../app/doubles/routing_remote_client.dart';

Map<String, Object?> _budgetRow(String id, String? categoryId, String limit) =>
    <String, Object?>{
      'id': id,
      'category_id': categoryId,
      'limit_amount': limit,
    };

RoutingRemoteClient _client({String generalLimit = '500.00'}) =>
    RoutingRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'e1', name: 'Comida'),
        ],
        'accounts': <Map<String, Object?>>[
          routingAccountRow(id: 'a1', name: 'Efectivo'),
        ],
        'movements': <Map<String, Object?>>[],
        'budgets': <Map<String, Object?>>[
          _budgetRow('b-general', null, generalLimit),
        ],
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
      'la pestaña Presupuesto carga al seleccionarse y recarga cada vez que '
      'se vuelve a seleccionar', (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await tester.tap(find.text('Presupuesto'));
    await tester.pumpAndSettle();
    expect(find.text('Presupuesto mensual'), findsOneWidget);
    expect(find.text(r'$500.00'), findsWidgets);
    final selectsAfterFirst = client.selectCounts['budgets'] ?? 0;
    expect(selectsAfterFirst, greaterThan(0));

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    client.rows['budgets'] = <Map<String, Object?>>[
      _budgetRow('b-general', null, '750.00'),
    ];

    await tester.tap(find.text('Presupuesto'));
    await tester.pumpAndSettle();
    expect(client.selectCounts['budgets'] ?? 0, greaterThan(selectsAfterFirst));
    expect(find.text(r'$750.00'), findsWidgets);
    expect(find.text(r'$500.00'), findsNothing);
  });

  testWidgets(
      'guardar una transacción recarga el presupuesto con el gasto nuevo '
      'mediante la señal compartida', (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await tester.tap(find.text('Presupuesto'));
    await tester.pumpAndSettle();
    expect(find.text('Gastado'), findsOneWidget);
    expect(find.text(r'$0.00'), findsWidgets);

    final selectsBeforeSave = client.selectCounts['movements'] ?? 0;
    await _createExpense(tester);

    expect(find.text('Presupuesto mensual'), findsOneWidget);
    expect(find.text(r'$120.50'), findsWidgets);
    expect(find.text(r'$379.50'), findsOneWidget);
    expect(
      client.selectCounts['movements'] ?? 0,
      greaterThan(selectsBeforeSave),
    );
  });
}
