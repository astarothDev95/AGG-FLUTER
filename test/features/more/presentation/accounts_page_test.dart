import 'package:agg/app.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../auth/doubles/auth_doubles.dart';
import '../../../app/doubles/routing_remote_client.dart';
import '../doubles/more_remote_client.dart';

MoreRemoteClient _client({bool withAccounts = true}) => MoreRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'c-food', name: 'Comida'),
        ],
        'accounts': <Map<String, Object?>>[
          if (withAccounts) routingAccountRow(id: 'a1', name: 'Efectivo'),
          if (withAccounts) routingAccountRow(id: 'a2', name: 'Caja de ahorro'),
        ],
        'movements': <Map<String, Object?>>[],
      },
    );

Future<void> _pump(WidgetTester tester, MoreRemoteClient client) async {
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

void main() {
  testWidgets('Cuentas lista las cuentas del usuario con su eliminación',
      (tester) async {
    final client = _client();
    await _pump(tester, client);
    await _goTo(tester, '/mas/cuentas');

    expect(find.widgetWithText(AppBar, 'Cuentas'), findsOneWidget);
    expect(find.text('Efectivo'), findsOneWidget);
    expect(find.text('Caja de ahorro'), findsOneWidget);
    expect(find.byKey(const Key('account_delete_a1')), findsOneWidget);
    expect(find.byKey(const Key('account_delete_a2')), findsOneWidget);
  });

  testWidgets(
      'Nueva cuenta reutiliza el diálogo, crea la cuenta remota y la muestra',
      (tester) async {
    final client = _client();
    await _pump(tester, client);
    await _goTo(tester, '/mas/cuentas');

    await tester.tap(find.byKey(const Key('accounts_add_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('new_account_dialog')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('new_account_name_field')),
      'Tarjeta',
    );
    await tester.tap(find.byKey(const Key('new_account_save_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('new_account_dialog')), findsNothing);
    expect(find.text('Tarjeta'), findsOneWidget);
    expect(
      client.rows['accounts']!.map((row) => row['name']),
      contains('Tarjeta'),
    );
  });

  testWidgets(
      'eliminar una cuenta pide confirmación, la borra en remoto y avisa '
      'Cuenta eliminada', (tester) async {
    final client = _client();
    await _pump(tester, client);
    await _goTo(tester, '/mas/cuentas');

    await tester.tap(find.byKey(const Key('account_delete_a2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete_account_dialog')), findsOneWidget);
    expect(find.textContaining('Caja de ahorro'), findsWidgets);

    await tester.tap(find.byKey(const Key('delete_account_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Caja de ahorro'), findsNothing);
    expect(client.deletedIds, contains('accounts:a2'));
    expect(find.text('Cuenta eliminada'), findsOneWidget);
  });

  testWidgets('una cuenta en uso muestra el mismo mensaje exacto',
      (tester) async {
    final client = _client()
      ..deleteFailures.add(const RemoteInUseFailure());
    await _pump(tester, client);
    await _goTo(tester, '/mas/cuentas');

    await tester.tap(find.byKey(const Key('account_delete_a1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete_account_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Efectivo'), findsOneWidget);
    expect(
      find.text('No se puede eliminar: tiene transacciones registradas.'),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsNothing);
  });

  testWidgets('sin cuentas muestra el estado vacío y ofrece crear una',
      (tester) async {
    final client = _client(withAccounts: false);
    await _pump(tester, client);
    await _goTo(tester, '/mas/cuentas');

    expect(find.byKey(const Key('accounts_empty')), findsOneWidget);
    expect(
      find.text('Aún no hay cuentas. Creá una para empezar.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('accounts_add_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('accounts_add_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('new_account_dialog')), findsOneWidget);
  });

  testWidgets('error de carga muestra mensaje y Reintentar recupera',
      (tester) async {
    final client = _client();
    await _pump(tester, client);
    client.selectFailures['accounts'] = <Object>[
      const RemoteFailure(RemoteFailure.unreachableMessage),
    ];
    await _goTo(tester, '/mas/cuentas');

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.byKey(const Key('accounts_retry_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('accounts_retry_button')));
    await tester.pumpAndSettle();
    expect(find.text('Efectivo'), findsOneWidget);
  });

  testWidgets('un fallo remoto al eliminar muestra el mensaje tipado',
      (tester) async {
    final client = _client()
      ..deleteFailures.add(
        const RemoteFailure(RemoteFailure.unreachableMessage, canRetry: true),
      );
    await _pump(tester, client);
    await _goTo(tester, '/mas/cuentas');

    await tester.tap(find.byKey(const Key('account_delete_a1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete_account_confirm')));
    await tester.pumpAndSettle();

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Efectivo'), findsNothing);
    expect(client.deletedIds, contains('accounts:a1'));
  });
}
