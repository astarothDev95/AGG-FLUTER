import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/budgets/domain/entities/savings_goal.dart';
import 'package:agg/features/budgets/presentation/view_models/budget_messages.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'budget_fixtures.dart';
import 'budget_page_harness.dart';

void _seed(BudgetPageHarness harness, {int extraCategories = 0}) {
  final now = DateTime.now();
  harness.data.categoryRepository.categories.addAll(<Category>[
    budgetCategory(id: 'food', name: 'Comida'),
    for (var i = 0; i < extraCategories; i++)
      budgetCategory(id: 'cat-$i', name: 'Categoría $i'),
  ]);
  harness.data.budgetRepository.budgets.addAll(<Budget>[
    budget(id: 'b-general', cents: 100000),
    budget(id: 'b-food', categoryId: 'food', cents: 30000),
    for (var i = 0; i < extraCategories; i++)
      budget(id: 'b-cat-$i', categoryId: 'cat-$i', cents: 10000),
  ]);
  harness.data.savingsGoalRepository.latest = SavingsGoal(
    name: 'Viaje',
    target: const Money.fromCents(500000),
    createdAt: DateTime(2025, 1, 1),
  );
  harness.data.movementRepository.movements.add(
    budgetMovement(
      id: 'm1',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 10000,
      date: DateTime(now.year, now.month, 2),
    ),
  );
}

void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('en ancho la píldora Meta de ahorro sigue abriendo el diálogo',
      (tester) async {
    final harness = BudgetPageHarness();
    _seed(harness);
    _setSize(tester, const Size(1024, 768));
    await pumpBudget(tester, harness, theme: AggTheme.light());

    expect(find.byKey(const Key('budget_wide_layout')), findsOneWidget);
    await tester.tap(find.byKey(const Key('budget_tab_goal')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('budget_goal_dialog')), findsOneWidget);
    expect(find.text(BudgetMessages.goalDialogTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('en ancho cada panel se desplaza de forma independiente',
      (tester) async {
    final harness = BudgetPageHarness();
    _seed(harness, extraCategories: 12);
    _setSize(tester, const Size(780, 360));
    await pumpBudget(tester, harness, theme: AggTheme.dark());

    final leftFinder = find.byKey(const Key('budget_pane_budget'));
    final rightFinder = find.byKey(const Key('budget_pane_savings'));
    expect(leftFinder, findsOneWidget);
    expect(rightFinder, findsOneWidget);
    ScrollableState stateOf(Finder pane) => tester.state<ScrollableState>(
          find.descendant(of: pane, matching: find.byType(Scrollable)),
        );
    final left = stateOf(leftFinder);
    final right = stateOf(rightFinder);
    expect(left.position.pixels, 0);
    expect(right.position.pixels, 0);

    await tester.drag(leftFinder, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(left.position.pixels, greaterThan(0));
    expect(right.position.pixels, 0);
    expect(tester.takeException(), isNull);
  });
}
