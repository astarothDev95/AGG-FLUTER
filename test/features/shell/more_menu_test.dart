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

Future<void> _pumpMore(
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
  await tester.tap(find.text('Más'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'el menú Más muestra Resumen mensual, Categorías, Cuentas, Acerca de '
      'AGG y Cerrar sesión en ese orden', (tester) async {
    await _pumpMore(tester);

    const labels = <String>[
      'Resumen mensual',
      'Categorías',
      'Cuentas',
      'Acerca de AGG',
      'Cerrar sesión',
    ];
    for (final label in labels) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    final ys = labels
        .map((label) => tester.getTopLeft(find.text(label)).dy)
        .toList();
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i], greaterThan(ys[i - 1]), reason: 'orden de ${labels[i]}');
    }
  });

  testWidgets(
      'Acerca de AGG abre un diálogo con propósito, versión y equipo, y '
      'Cerrar lo cierra', (tester) async {
    await _pumpMore(tester);

    await tester.tap(find.text('Acerca de AGG'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('about_dialog')), findsOneWidget);
    expect(
      find.textContaining(
        'AGG te ayuda a registrar, categorizar y visualizar tus ingresos y '
        'gastos',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Versión 1.0.0'), findsOneWidget);
    expect(
      find.textContaining('Danny Espinoza · Raúl Cedeño · Wagner Zambrano'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('about_dialog')), findsNothing);
  });
}
