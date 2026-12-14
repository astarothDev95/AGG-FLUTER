import 'package:agg/app.dart';
import 'package:agg/features/movements/domain/entities/movement.dart';
import 'package:agg/features/movements/domain/repositories/movement_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/auth/doubles/auth_doubles.dart';

const Key _summaryCard = Key('home_summary_card');
const Key _toggleAmounts = Key('home_toggle_amounts');
const Key _homeEmpty = Key('home_empty_state');
const Key _movementsMetric = Key('home_metric_movements');
const Key _categoriesMetric = Key('home_metric_categories');
const Key _categoryChart = Key('home_category_chart');
const Key _saveMovement = Key('save_movement_button');

Movement _movement({
  String account = 'Caja de ahorro',
  String category = 'Comida',
  double amount = 1500.50,
  DateTime? date,
}) =>
    Movement(
      amount: amount,
      date: date ?? DateTime(2026, 10, 15),
      account: account,
      category: category,
    );

class _FlakyMovementRepository implements MovementRepository {
  _FlakyMovementRepository(this._movements);

  final List<Movement> _movements;
  int getAllCalls = 0;

  @override
  Future<List<Movement>> getAll() async {
    getAllCalls++;
    if (getAllCalls == 1) {
      throw StateError('fallo simulado');
    }
    return List<Movement>.unmodifiable(_movements);
  }

  @override
  Future<void> save(Movement movement) async {
    _movements.add(movement);
  }
}

Future<void> _pumpSignedIn(
  WidgetTester tester, {
  List<Movement> movements = const <Movement>[],
}) async {
  final repository = FakeMovementRepository()
    ..movements.addAll(movements);
  await tester.pumpWidget(
    AggApp(
      movementRepository: repository,
      authRepository: FakeAuthRepository(session: testSession),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpLocal(
  WidgetTester tester, {
  MovementRepository? repository,
}) async {
  await tester.pumpWidget(
    AggApp(
      movementRepository: repository ?? FakeMovementRepository(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Inicio con identidad AGG original', () {
    testWidgets(
        'cabecera de marca, tarjeta verde y métricas solo con datos reales',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpSignedIn(
        tester,
        movements: <Movement>[
          _movement(category: 'Comida', amount: 1500.50),
          _movement(
            account: 'Tarjeta',
            category: 'Transporte',
            amount: 200.25,
          ),
        ],
      );

      expect(find.bySemanticsLabel('Logotipo AGG'), findsOneWidget);
      expect(find.text('AGG'), findsOneWidget);
      expect(
        find.text('Sesión iniciada como ana@example.com'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('sign_out_button')), findsOneWidget);
      expect(find.byKey(const Key('open_movements_button')), findsOneWidget);

      // La tarjeta resumen usa el verde AGG de la app original.
      final summary = tester.widget<Container>(find.byKey(_summaryCard));
      final decoration = summary.decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFF1E8E4E));
      expect(find.text('Total registrado'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(_summaryCard),
          matching: find.text(r'$ 1700.75'),
        ),
        findsOneWidget,
      );

      // Métricas derivadas de los movimientos registrados, no inventadas.
      expect(
        find.descendant(
          of: find.byKey(_movementsMetric),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(_categoriesMetric),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(find.text('Balance actual'), findsNothing);
      expect(find.text('Ingresos'), findsNothing);
      expect(find.text('Gastos'), findsNothing);

      // Gráfico de categorías con los datos reales disponibles.
      expect(find.byKey(_categoryChart), findsOneWidget);
      expect(find.text('Comida'), findsOneWidget);
      expect(find.text('Transporte'), findsOneWidget);
      expect(find.text('88%'), findsOneWidget);
      expect(find.text('12%'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('el control de visibilidad oculta y muestra los montos',
        (tester) async {
      await _pumpSignedIn(tester, movements: <Movement>[
        _movement(amount: 1500.50),
      ]);

      expect(find.text(r'$ 1500.50'), findsWidgets);
      await tester.tap(find.byKey(_toggleAmounts));
      await tester.pumpAndSettle();

      expect(find.text(r'$ 1500.50'), findsNothing);
      expect(find.text('••••'), findsWidgets);

      await tester.tap(find.byKey(_toggleAmounts));
      await tester.pumpAndSettle();
      expect(find.text(r'$ 1500.50'), findsWidgets);
    });

    testWidgets('estado vacío honesto sin métricas inventadas',
        (tester) async {
      await _pumpSignedIn(tester);

      expect(find.text('Total registrado'), findsOneWidget);
      expect(find.text(r'$ 0.00'), findsOneWidget);
      expect(find.byKey(_homeEmpty), findsOneWidget);
      expect(find.text('Todavía no registraste movimientos.'), findsOneWidget);
      expect(find.byKey(_categoryChart), findsOneWidget);
      expect(find.text('Balance actual'), findsNothing);
      expect(find.text('Ingresos'), findsNothing);
      expect(find.text('Gastos'), findsNothing);
    });

    testWidgets('error de carga ofrece reintento con el estado original',
        (tester) async {
      final repository = _FlakyMovementRepository(<Movement>[
        _movement(amount: 1500.50),
      ]);
      await tester.pumpWidget(
        AggApp(
          movementRepository: repository,
          authRepository: FakeAuthRepository(session: testSession),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No se pudieron leer los movimientos guardados.'),
        findsOneWidget,
      );
      expect(find.byKey(_homeEmpty), findsNothing);

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(repository.getAllCalls, 2);
      expect(find.text(r'$ 1500.50'), findsWidgets);
    });

    testWidgets(
        'barra inferior con destinos funcionales, botón central y sin pestañas inventadas',
        (tester) async {
      await _pumpSignedIn(tester);

      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('Historial'), findsOneWidget);
      expect(find.text('Registrar movimiento'), findsOneWidget);
      expect(find.text('Presupuesto'), findsNothing);
      expect(find.text('Más'), findsNothing);

      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();
      expect(find.text('Movimientos'), findsOneWidget);
      // El historial no duplica el rótulo Inicio, preservando el flujo previo.
      expect(find.text('Inicio'), findsNothing);
      expect(find.text('Registrar movimiento'), findsOneWidget);

      await tester.tap(find.text('Registrar movimiento'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo movimiento'), findsOneWidget);
    });
  });

  group('Historial de movimientos con identidad AGG original', () {
    testWidgets('estado vacío honesto y sin filtros no funcionales',
        (tester) async {
      await _pumpLocal(tester);

      expect(find.text('Movimientos'), findsOneWidget);
      expect(find.text('Todavía no registraste movimientos.'), findsOneWidget);
      expect(find.text('Ingresos'), findsNothing);
      expect(find.text('Egresos'), findsNothing);
      expect(find.text('Presupuesto'), findsNothing);
      expect(find.text('Más'), findsNothing);
      expect(find.text('Registrar movimiento'), findsOneWidget);
    });

    testWidgets('filas con insignia de categoría, cuenta, fecha y monto',
        (tester) async {
      await _pumpLocal(
        tester,
        repository: FakeMovementRepository()
          ..movements.addAll(<Movement>[
            _movement(category: 'Comida', amount: 1500.50),
            _movement(
              account: 'Tarjeta',
              category: 'Transporte',
              amount: 200.25,
              date: DateTime(2026, 9, 2),
            ),
          ]),
      );

      expect(find.text('Movimientos'), findsOneWidget);
      expect(find.text('Caja de ahorro · Comida'), findsOneWidget);
      expect(find.text(r'$ 1500.50'), findsOneWidget);
      expect(find.text('Tarjeta · Transporte'), findsOneWidget);
      expect(find.text(r'$ 200.25'), findsOneWidget);

      expect(
        find.descendant(
          of: find.byKey(const Key('movement_row_0')),
          matching: find.byIcon(Icons.restaurant_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('movement_row_1')),
          matching: find.byIcon(Icons.directions_car_rounded),
        ),
        findsOneWidget,
      );
      expect(find.text('Inicio'), findsNothing);
    });
  });

  group('Formulario de registro con identidad AGG original', () {
    testWidgets('campos, etiquetas y botón siguen el estilo de la app original',
        (tester) async {
      await _pumpLocal(tester);
      await tester.tap(find.text('Registrar movimiento'));
      await tester.pumpAndSettle();

      expect(find.text('Nuevo movimiento'), findsOneWidget);
      expect(find.text('Monto'), findsOneWidget);
      expect(find.text('Cuenta'), findsOneWidget);
      expect(find.text('Categoría'), findsOneWidget);
      expect(
        find.text(
          'Los movimientos se guardan solo en este dispositivo. '
          'La sincronización remota llega en la próxima etapa.',
        ),
        findsOneWidget,
      );

      final amountField = tester.widget<TextField>(
        find.byKey(const Key('movement_amount_field')),
      );
      expect(amountField.decoration!.filled, isTrue);
      expect(amountField.decoration!.prefixText, r'$ ');
      expect(amountField.decoration!.hintText, '0,00');
      final border = amountField.decoration!.border! as OutlineInputBorder;
      expect(border.borderRadius, BorderRadius.circular(12));

      final saveButton = tester.widget<FilledButton>(
        find.byKey(_saveMovement),
      );
      expect(saveButton.onPressed, isNotNull);
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.centerTitle, isTrue);
    });
  });
}
