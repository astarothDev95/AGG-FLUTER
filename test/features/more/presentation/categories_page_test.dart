import 'package:agg/app.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../auth/doubles/auth_doubles.dart';
import '../../../app/doubles/routing_remote_client.dart';
import '../doubles/more_remote_client.dart';

MoreRemoteClient _client() => MoreRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'c-food', name: 'Comida'),
          routingCategoryRow(
            id: 'c-pets',
            name: 'Mascotas',
            iconKey: 'PETS',
            colour: 0xFF008C5A,
            isDefault: false,
          ),
          routingCategoryRow(
            id: 'c-salary',
            name: 'Sueldo',
            type: 'income',
            iconKey: 'SALARY',
          ),
          routingCategoryRow(
            id: 'c-gift',
            name: 'Regalos',
            type: 'income',
            iconKey: 'GIFT',
            isDefault: false,
          ),
        ],
        'accounts': <Map<String, Object?>>[
          routingAccountRow(id: 'a1', name: 'Efectivo'),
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

int _countKeysWithPrefix(String prefix) => find
    .byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> && key.value.startsWith(prefix);
    })
    .evaluate()
    .length;

void main() {
  testWidgets(
      'Categorías lista con insignia y nombre, alterna Gastos/Ingresos y las '
      'predefinidas muestran Predefinida sin eliminar', (tester) async {
    final client = _client();
    await _pump(tester, client);
    await _goTo(tester, '/mas/categorias');

    expect(find.widgetWithText(AppBar, 'Categorías'), findsOneWidget);
    expect(find.byKey(const Key('categories_pill_expense')), findsOneWidget);
    expect(find.byKey(const Key('categories_pill_income')), findsOneWidget);
    expect(find.byKey(const Key('category_row_c-food')), findsOneWidget);
    expect(find.byKey(const Key('category_row_c-pets')), findsOneWidget);
    expect(find.text('Predefinida'), findsOneWidget);
    expect(find.byKey(const Key('category_delete_c-food')), findsNothing);
    expect(find.byKey(const Key('category_delete_c-pets')), findsOneWidget);

    await tester.tap(find.byKey(const Key('categories_pill_income')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category_row_c-salary')), findsOneWidget);
    expect(find.byKey(const Key('category_row_c-gift')), findsOneWidget);
    expect(find.byKey(const Key('category_row_c-food')), findsNothing);
    expect(find.text('Predefinida'), findsOneWidget);
  });

  testWidgets(
      'Nueva categoría reutiliza el diálogo de 14 íconos y 6 colores y crea '
      'una categoría remota del tipo seleccionado', (tester) async {
    final client = _client();
    await _pump(tester, client);
    await _goTo(tester, '/mas/categorias');
    await tester.tap(find.byKey(const Key('categories_pill_income')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('categories_add_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('new_category_dialog')), findsOneWidget);
    expect(_countKeysWithPrefix('new_category_icon_'), 14);
    expect(_countKeysWithPrefix('new_category_color_'), 6);

    await tester.enterText(
      find.byKey(const Key('new_category_name_field')),
      'Viajes',
    );
    await tester.tap(find.byKey(const Key('new_category_icon_travel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('new_category_color_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('new_category_save_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('new_category_dialog')), findsNothing);
    expect(find.text('Viajes'), findsOneWidget);
    final created = client.rows['categories']!
        .singleWhere((row) => row['name'] == 'Viajes');
    expect(created['type'], 'income');
    expect(created['icon_key'], 'TRAVEL');
    expect(created['colour'], 0xFFAB47BC);
    expect(created['is_default'], isFalse);
  });

  testWidgets(
      'eliminar una categoría personalizada pide confirmación, la borra en '
      'remoto y avisa Categoría eliminada', (tester) async {
    final client = _client();
    await _pump(tester, client);
    await _goTo(tester, '/mas/categorias');

    await tester.tap(find.byKey(const Key('category_delete_c-pets')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete_category_dialog')), findsOneWidget);
    expect(find.textContaining('Mascotas'), findsWidgets);

    await tester.tap(find.byKey(const Key('delete_category_confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('category_row_c-pets')), findsNothing);
    expect(client.deletedIds, contains('categories:c-pets'));
    expect(find.text('Categoría eliminada'), findsOneWidget);
  });

  testWidgets(
      'una categoría en uso muestra el mensaje exacto y no la elimina',
      (tester) async {
    final client = _client()
      ..deleteFailures.add(const RemoteInUseFailure());
    await _pump(tester, client);
    await _goTo(tester, '/mas/categorias');

    await tester.tap(find.byKey(const Key('category_delete_c-pets')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete_category_confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('category_row_c-pets')), findsOneWidget);
    expect(
      find.text('No se puede eliminar: tiene transacciones registradas.'),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsNothing);
  });

  testWidgets(
      'un fallo remoto al eliminar muestra el mensaje tipado y permite '
      'reintentar', (tester) async {
    final client = _client()
      ..deleteFailures.add(
        const RemoteFailure(RemoteFailure.unreachableMessage, canRetry: true),
      );
    await _pump(tester, client);
    await _goTo(tester, '/mas/categorias');

    await tester.tap(find.byKey(const Key('category_delete_c-pets')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete_category_confirm')));
    await tester.pumpAndSettle();

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category_row_c-pets')), findsNothing);
    expect(client.deletedIds, contains('categories:c-pets'));
  });

  testWidgets('error de carga muestra mensaje y Reintentar recupera',
      (tester) async {
    final client = _client();
    await _pump(tester, client);
    client.selectFailures['categories'] = <Object>[
      const RemoteFailure(RemoteFailure.unreachableMessage),
    ];
    await _goTo(tester, '/mas/categorias');

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.byKey(const Key('categories_retry_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('categories_retry_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category_row_c-food')), findsOneWidget);
  });

  testWidgets('muestra estado vacío cuando no hay categorías', (tester) async {
    final client = MoreRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[],
        'accounts': <Map<String, Object?>>[
          routingAccountRow(id: 'a1', name: 'Efectivo'),
        ],
        'movements': <Map<String, Object?>>[],
      },
    );
    await _pump(tester, client);
    await _goTo(tester, '/mas/categorias');

    expect(find.byKey(const Key('categories_empty')), findsOneWidget);
    expect(find.text('Aún no hay categorías de este tipo.'), findsOneWidget);
  });
}
