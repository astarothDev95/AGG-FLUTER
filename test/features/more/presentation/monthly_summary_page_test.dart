import 'package:agg/app.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/history/presentation/value/spanish_month.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../auth/doubles/auth_doubles.dart';
import '../../../app/doubles/routing_remote_client.dart';
import '../doubles/more_remote_client.dart';

MoreRemoteClient _client({required DateTime now}) => MoreRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'food', name: 'Comida'),
          routingCategoryRow(
            id: 'transport',
            name: 'Transporte',
            iconKey: 'TRANSPORT',
            colour: 0xFF42A5F5,
          ),
          routingCategoryRow(
            id: 'salary',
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
            categoryId: 'salary',
            type: 'income',
            amount: '1000.00',
            date: DateTime(now.year, now.month, 5),
          ),
          routingMovementRow(
            id: 'm2',
            categoryId: 'food',
            type: 'expense',
            amount: '300.00',
            date: DateTime(now.year, now.month, 6),
          ),
          routingMovementRow(
            id: 'm3',
            categoryId: 'transport',
            type: 'expense',
            amount: '100.00',
            date: DateTime(now.year, now.month, 7),
          ),
          routingMovementRow(
            id: 'm4',
            categoryId: 'salary',
            type: 'income',
            amount: '800.00',
            date: DateTime(now.year, now.month - 1, 5),
          ),
          routingMovementRow(
            id: 'm5',
            categoryId: 'food',
            type: 'expense',
            amount: '200.00',
            date: DateTime(now.year, now.month - 1, 6),
          ),
        ],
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
  testWidgets(
      'Resumen mensual muestra balance, variaciones, insight, categorías y '
      'la navegación de mes con siguiente deshabilitado al mes actual',
      (tester) async {
    final now = DateTime.now();
    final current = DateTime(now.year, now.month, 1);
    final previous = DateTime(now.year, now.month - 1, 1);
    final client = _client(now: now);
    await _pump(tester, client);
    await _goTo(tester, '/mas/resumen');

    expect(find.widgetWithText(AppBar, 'Resumen mensual'), findsOneWidget);
    expect(find.text(formatSpanishMonthYear(current)), findsOneWidget);
    expect(find.text('Balance del mes'), findsOneWidget);
    expect(find.text(r'$600.00'), findsWidgets);
    expect(find.text('vs. mes anterior: \$600.00'), findsOneWidget);
    expect(find.text(r'$1,000.00'), findsOneWidget);
    expect(find.text(r'$400.00'), findsOneWidget);
    expect(find.byKey(const Key('summary_income_change')), findsOneWidget);
    expect(find.text('↑ 25%'), findsOneWidget);
    expect(find.text('↑ 100%'), findsOneWidget);
    expect(
      find.text('Has gastado 100% más que el mes anterior.'),
      findsOneWidget,
    );

    final incomeChange = tester.widget<Text>(
      find.byKey(const Key('summary_income_change')),
    );
    expect(incomeChange.style?.color, AggPalette.incomeGreen);
    final expenseChange = tester.widget<Text>(
      find.byKey(const Key('summary_expense_change')),
    );
    expect(expenseChange.style?.color, AggPalette.expenseRed);

    expect(find.text('Gastos por categoría'), findsOneWidget);
    expect(find.text('Comida'), findsOneWidget);
    expect(find.text(r'$300.00'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('Transporte'), findsOneWidget);
    expect(find.text(r'$100.00'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    final foodBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('summary_category_bar_food')),
    );
    expect(foodBar.value, closeTo(0.75, 1e-12));
    expect(foodBar.color, const Color(0xFFF5A623));

    final nextButton = tester.widget<IconButton>(
      find.byKey(const Key('summary_next_month_button')),
    );
    expect(nextButton.onPressed, isNull);

    await tester.tap(find.byKey(const Key('summary_previous_month_button')));
    await tester.pumpAndSettle();
    expect(find.text(formatSpanishMonthYear(previous)), findsOneWidget);
    final previousNext = tester.widget<IconButton>(
      find.byKey(const Key('summary_next_month_button')),
    );
    expect(previousNext.onPressed, isNotNull);
    expect(find.text('Sin datos del mes anterior'), findsNWidgets(2));
    expect(
      find.text('Sin gastos del mes anterior para comparar.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('summary_next_month_button')));
    await tester.pumpAndSettle();
    expect(find.text(formatSpanishMonthYear(current)), findsOneWidget);
  });

  testWidgets(
      'variaciones buenas son verdes (ingreso que baja rojo, gasto que baja '
      'verde)', (tester) async {
    final now = DateTime.now();
    final client = MoreRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'food', name: 'Comida'),
          routingCategoryRow(
            id: 'salary',
            name: 'Sueldo',
            type: 'income',
            iconKey: 'SALARY',
          ),
        ],
        'accounts': <Map<String, Object?>>[
          routingAccountRow(id: 'a1', name: 'Efectivo'),
        ],
        'movements': <Map<String, Object?>>[
          routingMovementRow(
            id: 'm1',
            categoryId: 'salary',
            type: 'income',
            amount: '800.00',
            date: DateTime(now.year, now.month, 5),
          ),
          routingMovementRow(
            id: 'm2',
            categoryId: 'food',
            type: 'expense',
            amount: '100.00',
            date: DateTime(now.year, now.month, 6),
          ),
          routingMovementRow(
            id: 'm3',
            categoryId: 'salary',
            type: 'income',
            amount: '1000.00',
            date: DateTime(now.year, now.month - 1, 5),
          ),
          routingMovementRow(
            id: 'm4',
            categoryId: 'food',
            type: 'expense',
            amount: '200.00',
            date: DateTime(now.year, now.month - 1, 6),
          ),
        ],
      },
    );
    await _pump(tester, client);
    await _goTo(tester, '/mas/resumen');

    final incomeChange = tester.widget<Text>(
      find.byKey(const Key('summary_income_change')),
    );
    expect(find.text('↓ 20%'), findsOneWidget);
    expect(incomeChange.style?.color, AggPalette.expenseRed);
    final expenseChange = tester.widget<Text>(
      find.byKey(const Key('summary_expense_change')),
    );
    expect(find.text('↓ 50%'), findsOneWidget);
    expect(expenseChange.style?.color, AggPalette.incomeGreen);
    expect(find.text('Has gastado 50% menos que el mes anterior.'), findsOneWidget);
  });

  testWidgets('balance negativo se muestra con «- \$»', (tester) async {
    final now = DateTime.now();
    final client = MoreRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'food', name: 'Comida'),
        ],
        'accounts': <Map<String, Object?>>[
          routingAccountRow(id: 'a1', name: 'Efectivo'),
        ],
        'movements': <Map<String, Object?>>[
          routingMovementRow(
            id: 'm1',
            categoryId: 'food',
            type: 'expense',
            amount: '250.00',
            date: DateTime(now.year, now.month, 6),
          ),
        ],
      },
    );
    await _pump(tester, client);
    await _goTo(tester, '/mas/resumen');

    expect(find.text(r'- $250.00'), findsOneWidget);
  });

  testWidgets('sin movimientos del mes muestra el estado vacío',
      (tester) async {
    final client = MoreRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          routingCategoryRow(id: 'food', name: 'Comida'),
        ],
        'accounts': <Map<String, Object?>>[
          routingAccountRow(id: 'a1', name: 'Efectivo'),
        ],
        'movements': <Map<String, Object?>>[],
      },
    );
    await _pump(tester, client);
    await _goTo(tester, '/mas/resumen');

    expect(find.byKey(const Key('summary_empty')), findsOneWidget);
    expect(find.text('No hay movimientos registrados en este mes.'), findsOneWidget);
  });

  testWidgets('error remoto muestra mensaje y Reintentar recupera',
      (tester) async {
    final now = DateTime.now();
    final client = _client(now: now);
    await _pump(tester, client);
    client.selectFailures['movements'] = <Object>[
      const RemoteFailure(RemoteFailure.unreachableMessage),
    ];
    await _goTo(tester, '/mas/resumen');

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.byKey(const Key('summary_retry_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('summary_retry_button')));
    await tester.pumpAndSettle();
    expect(find.text('Balance del mes'), findsOneWidget);
  });
}
