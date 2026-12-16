import 'package:agg/app.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/auth/doubles/auth_doubles.dart';
import '../features/home/doubles/home_doubles.dart';

const Key _toggleAmounts = Key('home_toggle_amounts');

FakeRemoteClient _homeRemoteClient() {
  final now = DateTime.now();
  return FakeRemoteClient(
    rows: <String, List<Map<String, Object?>>>{
      'categories': <Map<String, Object?>>[
        categoryRow(id: 'food', name: 'Comida', type: 'expense'),
        categoryRow(id: 'salary', name: 'Sueldo', type: 'income'),
      ],
      'movements': <Map<String, Object?>>[
        movementRow(
          id: 'm1',
          categoryId: 'salary',
          type: 'income',
          amount: '1500.50',
          date: DateTime(now.year, now.month, 1),
        ),
        movementRow(
          id: 'm2',
          categoryId: 'food',
          type: 'expense',
          amount: '200.25',
          date: DateTime(now.year, now.month, 2),
        ),
      ],
    },
  );
}

Future<void> _pumpSignedIn(
  WidgetTester tester, {
  FakeRemoteClient? remoteClient,
}) async {
  await tester.pumpWidget(
    AggApp(
      authRepository: FakeAuthRepository(session: testSession),
      remoteClient: remoteClient ?? _homeRemoteClient(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Inicio con identidad AGG original', () {
    testWidgets(
        'cabecera de marca, tarjeta verde y métricas con datos remotos reales',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpSignedIn(tester);

      expect(find.bySemanticsLabel('Logotipo AGG'), findsOneWidget);
      expect(find.text('AGG'), findsOneWidget);
      expect(find.text('Hola, Usuario 👋'), findsOneWidget);
      expect(find.byKey(const Key('home_profile_button')), findsOneWidget);
      expect(find.text('Balance actual'), findsOneWidget);

      final card = tester.widget<Card>(find.byKey(const Key('home_balance_card')));
      expect(card.color, const Color(0xFF1E8E4E));
      expect(
        find.descendant(
          of: find.byKey(const Key('home_balance_card')),
          matching: find.text(r'$1,300.25'),
        ),
        findsOneWidget,
      );

      expect(find.text('Ingresos'), findsOneWidget);
      expect(find.text('Gastos'), findsOneWidget);
      expect(find.text(r'$1,500.50'), findsWidgets);
      expect(find.text(r'$200.25'), findsWidgets);
      expect(find.text('Gastos por categoría'), findsOneWidget);
      expect(find.text('Comida'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('el control de visibilidad oculta y muestra los montos',
        (tester) async {
      await _pumpSignedIn(tester);

      expect(find.text(r'$1,300.25'), findsOneWidget);
      await tester.tap(find.byKey(_toggleAmounts));
      await tester.pumpAndSettle();

      expect(find.text(r'$1,300.25'), findsNothing);
      expect(find.text('••••'), findsWidgets);

      await tester.tap(find.byKey(_toggleAmounts));
      await tester.pumpAndSettle();
      expect(find.text(r'$1,300.25'), findsOneWidget);
    });

    testWidgets('estado vacío honesto sin métricas inventadas',
        (tester) async {
      await _pumpSignedIn(tester, remoteClient: FakeRemoteClient());

      expect(find.text('Balance actual'), findsOneWidget);
      expect(find.text(r'$0.00'), findsNWidgets(3));
      expect(find.text('Aún no hay gastos este mes'), findsOneWidget);
      expect(
        find.text('Sin gastos del mes anterior para comparar.'),
        findsOneWidget,
      );
    });

    testWidgets('error de carga ofrece reintento con el estado original',
        (tester) async {
      final client = _homeRemoteClient()
        ..selectFailures.add(
          const RemoteFailure(RemoteFailure.unreachableMessage),
        );
      await _pumpSignedIn(tester, remoteClient: client);

      expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
      expect(find.byKey(const Key('home_retry_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('home_retry_button')));
      await tester.pumpAndSettle();

      expect(find.text(r'$1,300.25'), findsOneWidget);
    });

    testWidgets(
        'barra inferior con cuatro pestañas, botón central y navegación',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpSignedIn(tester, remoteClient: FakeRemoteClient());

      for (final label in <String>[
        'Inicio',
        'Historial',
        'Presupuesto',
        'Más',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Registrar movimiento'), findsNothing);
      expect(find.bySemanticsLabel('Nueva transacción'), findsOneWidget);

      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
      expect(find.text('Todavía no hay transacciones.'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Nueva transacción'));
      await tester.pumpAndSettle();
      expect(find.text('Nueva transacción'), findsOneWidget);
      semantics.dispose();
    });
  });

}
