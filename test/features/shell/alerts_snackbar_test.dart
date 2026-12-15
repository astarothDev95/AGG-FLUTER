import 'package:agg/app.dart';
import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/doubles/auth_doubles.dart';
import '../../app/doubles/routing_remote_client.dart';

class _FailingBudgetsClient extends RoutingRemoteClient {
  _FailingBudgetsClient({required super.rows});

  @override
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
    Map<String, Object> filters = const <String, Object>{},
    RemoteSort? sort,
  }) {
    if (table == 'budgets') {
      throw const RemoteFailure(RemoteFailure.unreachableMessage);
    }
    return super.selectAll(table, filters: filters, sort: sort);
  }
}

RoutingRemoteClient _client() {
  final now = DateTime.now();
  return RoutingRemoteClient(
    rows: <String, List<Map<String, Object?>>>{
      'categories': <Map<String, Object?>>[
        routingCategoryRow(id: 'e1', name: 'Comida'),
      ],
      'accounts': <Map<String, Object?>>[
        routingAccountRow(id: 'a1', name: 'Efectivo'),
      ],
      'movements': <Map<String, Object?>>[
        routingMovementRow(
          id: 'm1',
          categoryId: 'e1',
          type: 'expense',
          amount: '70.00',
          date: DateTime(now.year, now.month, 2),
        ),
      ],
      'budgets': <Map<String, Object?>>[
        <String, Object?>{
          'id': 'b-general',
          'category_id': null,
          'limit_amount': '100.00',
        },
      ],
    },
  );
}

Future<void> _pumpSignedIn(
  WidgetTester tester,
  RemoteClient client,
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

Future<void> _saveExpense(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Nueva transacción'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('transaction_amount_field')),
    '20,00',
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
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('transaction_save_button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'al cruzar un umbral muestra el aviso del shell tras volver del '
      'formulario', (tester) async {
    final client = _client();
    await _pumpSignedIn(tester, client);

    await _saveExpense(tester);

    expect(find.text('Hola, Usuario 👋'), findsOneWidget);
    expect(
      find.text('Se cruzó un umbral de presupuesto. Revisá tu progreso.'),
      findsOneWidget,
    );
    expect(client.rows['movements'], hasLength(2));
  });

  testWidgets(
      'si falla la comprobación muestra el segundo aviso y conserva el gasto',
      (tester) async {
    final client = _FailingBudgetsClient(rows: _client().rows);
    await _pumpSignedIn(tester, client);

    await _saveExpense(tester);

    expect(find.text('Hola, Usuario 👋'), findsOneWidget);
    expect(
      find.text(
        'El gasto se guardó, pero no se pudo comprobar el presupuesto.',
      ),
      findsOneWidget,
    );
    expect(client.rows['movements'], hasLength(2));
  });
}
