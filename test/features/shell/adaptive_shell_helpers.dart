import 'package:agg/app.dart';
import 'package:agg/core/remote/remote_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/doubles/auth_doubles.dart';
import '../../app/doubles/routing_remote_client.dart';

/// Etiquetas de las cuatro pestañas en el orden de la app original (S18).
const List<String> adaptiveTabLabels = <String>[
  'Inicio',
  'Historial',
  'Presupuesto',
  'Más',
];

/// Cliente remoto en memoria con categorías y cuentas mínimas (S17).
RoutingRemoteClient adaptiveShellClient() => RoutingRemoteClient(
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
        'movements': <Map<String, Object?>>[],
      },
    );

/// Cambia el tamaño lógico de la ventana de prueba y espera el redibujado.
Future<void> setViewSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  await tester.pumpAndSettle();
}

/// Monta la app real con sesión y dobles a [size] y [brightness] (S17, S18).
Future<void> pumpAdaptiveShell(
  WidgetTester tester,
  Size size, {
  Brightness brightness = Brightness.light,
  RemoteClient? client,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.pumpWidget(
    AggApp(
      authRepository: FakeAuthRepository(session: testSession),
      remoteClient: client ?? adaptiveShellClient(),
    ),
  );
  await tester.pumpAndSettle();
}
