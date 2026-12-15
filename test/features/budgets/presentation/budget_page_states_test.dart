import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/budgets/domain/entities/savings_goal.dart';
import 'package:agg/features/budgets/presentation/view_models/budget_messages.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'budget_fixtures.dart';
import 'budget_page_harness.dart';

void _seedData(BudgetPageHarness harness) {
  final now = DateTime.now();
  final month = DateTime(now.year, now.month, 2);
  final previous = DateTime(now.year, now.month - 1, 2);
  harness.data.categoryRepository.categories.addAll(<Category>[
    budgetCategory(id: 'food', name: 'Comida', colour: 0xFFF5A623),
    budgetCategory(
      id: 'salary',
      name: 'Sueldo',
      type: CategoryType.income,
      iconKey: CategoryIcon.salary,
    ),
  ]);
  harness.data.budgetRepository.budgets.addAll(<Budget>[
    budget(id: 'b-general', cents: 100000),
    budget(id: 'b-food', categoryId: 'food', cents: 30000),
    budget(id: 'b-income', categoryId: 'salary', cents: 50000),
  ]);
  harness.data.savingsGoalRepository.latest = SavingsGoal(
    name: 'Viaje',
    target: const Money.fromCents(500000),
    createdAt: DateTime(2025, 1, 1),
  );
  harness.data.movementRepository.movements.addAll(<RegisteredMovement>[
    budgetMovement(
      id: 'm1',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 10000,
      date: month,
    ),
    budgetMovement(
      id: 'm2',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 2000,
      date: previous,
    ),
    budgetMovement(
      id: 'm3',
      categoryId: 'salary',
      type: CategoryType.income,
      cents: 300000,
      date: month,
    ),
  ]);
}

void main() {
  testWidgets(
      'muestra carga y luego título, píldoras, tarjeta general, filas de '
      'egreso y meta con formato y porcentajes truncados', (tester) async {
    final harness = BudgetPageHarness();
    _seedData(harness);
    final gate = Completer<void>();
    harness.data.movementRepository.gate = gate;

    await pumpBudget(tester, harness, settle: false);
    expect(find.byKey(const Key('budget_loading')), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Presupuesto'), findsOneWidget);
    expect(find.byKey(const Key('budget_tab_budget')), findsOneWidget);
    expect(find.text(BudgetMessages.goalTab), findsWidgets);

    expect(find.text('Presupuesto mensual'), findsOneWidget);
    expect(find.text(r'$1,000.00'), findsOneWidget);
    expect(find.text('Gastado'), findsOneWidget);
    expect(find.text('Disponible'), findsOneWidget);
    expect(find.text(r'$100.00'), findsOneWidget);
    expect(find.text(r'$900.00'), findsOneWidget);
    expect(find.byKey(const Key('budget_general_percent')), findsOneWidget);
    expect(find.text('10%'), findsOneWidget);
    final generalBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('budget_general_progress')),
    );
    expect(generalBar.value, closeTo(0.1, 1e-12));

    expect(find.text('Por categoría'), findsOneWidget);
    expect(find.byKey(const Key('budget_category_row_food')), findsOneWidget);
    expect(find.byKey(const Key('budget_category_row_salary')), findsNothing);
    expect(find.text(r'$100.00 de $300.00'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    final foodBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('budget_category_progress_food')),
    );
    expect(foodBar.color, const Color(0xFFF5A623));
    expect(foodBar.value, closeTo(1 / 3, 1e-12));

    expect(find.byKey(const Key('budget_goal_card')), findsOneWidget);
    expect(find.text('Viaje'), findsOneWidget);
    expect(find.text(r'$2,880.00 / $5,000.00'), findsOneWidget);
    expect(find.text('57%'), findsOneWidget);
    final goalBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('budget_goal_progress')),
    );
    expect(goalBar.value, closeTo(288000 / 500000, 1e-12));
  });

  testWidgets('estado vacío muestra guion, mensaje y acciones de alta',
      (tester) async {
    final harness = BudgetPageHarness();
    harness.data.movementRepository.movements.add(
      budgetMovement(
        id: 'm1',
        categoryId: 'food',
        type: CategoryType.expense,
        cents: 1500,
        date: DateTime.now(),
      ),
    );

    await pumpBudget(tester, harness);

    expect(find.text('—'), findsOneWidget);
    expect(find.text(r'$15.00'), findsOneWidget);
    expect(find.text(r'$0.00'), findsOneWidget);
    expect(find.text('Todavía no hay límites por categoría. '
        'Agregá un límite para empezar.'), findsOneWidget);
    expect(find.text('Añadir límite'), findsOneWidget);
    expect(find.text('Configurá una meta y avanzá hacia tus objetivos.'),
        findsOneWidget);
    expect(find.text('Configurar'), findsNWidgets(2));
    expect(find.text('Editar'), findsNothing);
  });

  testWidgets('error remoto muestra mensaje y Reintentar recupera',
      (tester) async {
    final harness = BudgetPageHarness();
    harness.data.budgetRepository.getAllFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    harness.data.budgetRepository.budgets.add(
      budget(id: 'b-general', cents: 50000),
    );

    await pumpBudget(tester, harness);
    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    await tester.tap(find.byKey(const Key('budget_retry_button')));
    await tester.pumpAndSettle();

    expect(harness.data.budgetRepository.getAllCalls, 2);
    expect(find.text(r'$500.00'), findsWidgets);
    expect(find.text('Por categoría'), findsOneWidget);
  });

  testWidgets('se lee en tema oscuro sin excepciones', (tester) async {
    final harness = BudgetPageHarness();
    _seedData(harness);
    final dark = AggTheme.dark();

    await pumpBudget(tester, harness, theme: dark);

    expect(find.text('Por categoría'), findsOneWidget);
    expect(find.text('Viaje'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final heading = tester.widget<Text>(find.text('Por categoría'));
    expect(heading.style?.color, dark.colorScheme.onSurface);
  });
}
