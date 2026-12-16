import 'package:agg/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../auth/doubles/auth_doubles.dart';
import '../../../app/doubles/routing_remote_client.dart';

/// Tamaños de la matriz adaptable de Más (S18).
const List<Size> adaptiveMoreSizes = <Size>[
  Size(360, 780),
  Size(780, 360),
  Size(1024, 768),
  Size(1280, 800),
];

/// Cliente en memoria con categorías, cuenta y movimientos de dos meses.
RoutingRemoteClient adaptiveMoreClient() {
  final now = DateTime.now();
  return RoutingRemoteClient(
    rows: <String, List<Map<String, Object?>>>{
      'categories': <Map<String, Object?>>[
        routingCategoryRow(id: 'c-food', name: 'Comida'),
        routingCategoryRow(
          id: 'c-salary',
          name: 'Sueldo',
          type: 'income',
          iconKey: 'SALARY',
          colour: 0xFF008C5A,
        ),
      ],
      'accounts': <Map<String, Object?>>[
        routingAccountRow(id: 'a1', name: 'Efectivo'),
      ],
      'movements': <Map<String, Object?>>[
        routingMovementRow(
          id: 'm1',
          categoryId: 'c-salary',
          type: 'income',
          amount: '1000.00',
          date: DateTime(now.year, now.month, 5),
        ),
        routingMovementRow(
          id: 'm2',
          categoryId: 'c-food',
          type: 'expense',
          amount: '250.00',
          date: DateTime(now.year, now.month, 6),
        ),
        routingMovementRow(
          id: 'm3',
          categoryId: 'c-food',
          type: 'expense',
          amount: '100.00',
          date: DateTime(now.year, now.month - 1, 6),
        ),
      ],
    },
  );
}

/// Monta la app real a [size], con tema [brightness] y navega a [location].
Future<FakeAuthRepository> pumpAdaptiveMore(
  WidgetTester tester, {
  required Size size,
  Brightness brightness = Brightness.light,
  String? location,
  RoutingRemoteClient? client,
  FakeAuthRepository? auth,
}) async {
  final repository = auth ?? FakeAuthRepository(session: testSession);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.pumpWidget(
    AggApp(
      authRepository: repository,
      remoteClient: client ?? adaptiveMoreClient(),
    ),
  );
  await tester.pumpAndSettle();
  if (location != null) {
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);
    await tester.pumpAndSettle();
  }
  return repository;
}

/// Ruta actual del router de la app (S18).
String currentLocation(WidgetTester tester) {
  final context = tester.element(find.byType(Navigator).first);
  final delegate = GoRouter.of(context).routerDelegate;
  return delegate.currentConfiguration.uri.path;
}
