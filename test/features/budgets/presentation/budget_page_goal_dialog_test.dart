import 'package:agg/features/budgets/domain/entities/savings_goal.dart';
import 'package:agg/features/budgets/presentation/view_models/budget_messages.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'budget_fixtures.dart';
import 'budget_page_harness.dart';

void _addMovement(
  BudgetPageHarness harness, {
  required CategoryType type,
  required int cents,
}) {
  harness.data.movementRepository.movements.add(
    budgetMovement(
      id: 'm-${type.name}-$cents',
      categoryId: type == CategoryType.income ? 'salary' : 'food',
      type: type,
      cents: cents,
      date: DateTime.now(),
    ),
  );
}

void main() {
  testWidgets(
      'la píldora Meta de ahorro abre el diálogo con validación exacta que '
      'se limpia al editar y guarda nombre y objetivo', (tester) async {
    final harness = BudgetPageHarness();
    harness.data.savingsGoalRepository.latest = SavingsGoal(
      name: 'Viaje',
      target: const Money.fromCents(100000),
      createdAt: DateTime(2026, 1, 1),
    );
    _addMovement(harness, type: CategoryType.income, cents: 50000);
    await pumpBudget(tester, harness);

    expect(find.text(r'$500.00 / $1,000.00'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);

    await tester.tap(find.byKey(const Key('budget_tab_goal')));
    await tester.pumpAndSettle();
    expect(find.text('Configurar meta de ahorro'), findsOneWidget);
    expect(
      find.text('Ingresá un nombre y un monto objetivo mayor que cero.'),
      findsNothing,
    );
    final nameField = tester.widget<TextField>(
      find.byKey(const Key('budget_goal_name_input')),
    );
    final targetField = tester.widget<TextField>(
      find.byKey(const Key('budget_goal_target_input')),
    );
    expect(nameField.controller?.text, 'Viaje');
    expect(targetField.controller?.text, '1000.00');

    await tester.enterText(
      find.byKey(const Key('budget_goal_name_input')),
      '   ',
    );
    await tester.enterText(
      find.byKey(const Key('budget_goal_target_input')),
      '0',
    );
    await tester.tap(find.byKey(const Key('budget_goal_save_button')));
    await tester.pumpAndSettle();
    expect(
      find.text('Ingresá un nombre y un monto objetivo mayor que cero.'),
      findsOneWidget,
    );
    expect(find.text('Configurar meta de ahorro'), findsOneWidget);
    expect(harness.data.savingsGoalRepository.upsertCalls, isEmpty);

    await tester.enterText(
      find.byKey(const Key('budget_goal_name_input')),
      'Auto nuevo',
    );
    await tester.pump();
    expect(
      find.text('Ingresá un nombre y un monto objetivo mayor que cero.'),
      findsNothing,
    );
    await tester.enterText(
      find.byKey(const Key('budget_goal_target_input')),
      '2000,50',
    );
    await tester.tap(find.byKey(const Key('budget_goal_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Configurar meta de ahorro'), findsNothing);
    expect(find.text('Auto nuevo'), findsOneWidget);
    expect(find.text(r'$500.00 / $2,000.50'), findsOneWidget);
    expect(find.text('24%'), findsOneWidget);
    expect(harness.data.savingsGoalRepository.upsertCalls.single,
        (name: 'Auto nuevo', target: const Money.fromCents(200050)));
  });

  testWidgets('desde Configurar sin meta crea la meta y la tarjeta la muestra',
      (tester) async {
    final harness = BudgetPageHarness();
    _addMovement(harness, type: CategoryType.income, cents: 10000);
    await pumpBudget(tester, harness);

    expect(find.text(BudgetMessages.goalEmpty), findsOneWidget);
    await tester.tap(find.byKey(const Key('budget_goal_edit')));
    await tester.pumpAndSettle();
    expect(find.text('Configurar meta de ahorro'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('budget_goal_name_input')),
      'Casa',
    );
    await tester.enterText(
      find.byKey(const Key('budget_goal_target_input')),
      '500',
    );
    await tester.tap(find.byKey(const Key('budget_goal_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Casa'), findsOneWidget);
    expect(find.text(r'$100.00 / $500.00'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    expect(find.byKey(const Key('budget_goal_edit')), findsOneWidget);
    expect(find.text('Editar'), findsWidgets);
  });

  testWidgets('una meta alcanzada se marca completa con ratio y porcentaje 100',
      (tester) async {
    final harness = BudgetPageHarness();
    harness.data.savingsGoalRepository.latest = SavingsGoal(
      name: 'Fondo',
      target: const Money.fromCents(100000),
      createdAt: DateTime(2026, 1, 1),
    );
    _addMovement(harness, type: CategoryType.income, cents: 150000);
    await pumpBudget(tester, harness);

    expect(find.text(r'$1,500.00 / $1,000.00'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Meta completada'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('budget_goal_progress')),
    );
    expect(bar.value, 1.0);
  });
}
