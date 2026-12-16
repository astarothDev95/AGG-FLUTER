import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/budgets/domain/entities/savings_goal.dart';
import 'package:agg/features/budgets/presentation/view_models/budget_messages.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/ui/adaptive/agg_breakpoints.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'budget_fixtures.dart';
import 'budget_page_harness.dart';

void _seed(BudgetPageHarness harness, {int extraCategories = 0}) {
  final now = DateTime.now();
  final month = DateTime(now.year, now.month, 2);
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
      date: month,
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
  const sizes = <Size>[
    Size(360, 780),
    Size(780, 360),
    Size(1024, 768),
    Size(1280, 800),
  ];
  for (final size in sizes) {
    for (final dark in const <bool>[false, true]) {
      testWidgets(
          'presupuesto ${size.width.toInt()}x${size.height.toInt()} '
          '${dark ? 'oscuro' : 'claro'} sin desbordes y con la estructura '
          'adaptativa correcta', (tester) async {
        final harness = BudgetPageHarness();
        _seed(harness, extraCategories: 2);
        _setSize(tester, size);
        await pumpBudget(
          tester,
          harness,
          theme: dark ? AggTheme.dark() : AggTheme.light(),
        );

        expect(tester.takeException(), isNull);
        expect(
          find.widgetWithText(AppBar, BudgetMessages.title),
          findsOneWidget,
        );
        expect(find.byKey(const Key('budget_tab_budget')), findsOneWidget);
        final goalTab = find.byKey(const Key('budget_tab_goal'));
        expect(goalTab, findsOneWidget);

        if (AggBreakpoints.isWide(size.width)) {
          final rowFinder = find.byKey(const Key('budget_wide_layout'));
          expect(rowFinder, findsOneWidget);
          final left = find.byKey(const Key('budget_pane_budget'));
          final right = find.byKey(const Key('budget_pane_savings'));
          expect(left, findsOneWidget);
          expect(right, findsOneWidget);

          expect(
            find.descendant(
              of: left,
              matching: find.byKey(const Key('budget_general_card')),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: left,
              matching: find.text(BudgetMessages.categories),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: left,
              matching: find.text(BudgetMessages.addCategoryLimit),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: left,
              matching: find.byKey(const Key('budget_category_row_food')),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: right,
              matching: find.byKey(const Key('budget_goal_card')),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(of: right, matching: find.text('Viaje')),
            findsOneWidget,
          );

          final leftRect = tester.getRect(left);
          final rightRect = tester.getRect(right);
          final rowRect = tester.getRect(rowFinder);
          expect(leftRect.width, closeTo(rightRect.width, 0.01));
          expect(leftRect.height, closeTo(rightRect.height, 0.01));
          expect(rightRect.left - leftRect.right, closeTo(24, 0.01));
          expect(leftRect.left, closeTo(24, 0.01));
          expect(rowRect.right, closeTo(size.width - 24, 0.01));
          expect(tester.getRect(goalTab).right, closeTo(size.width - 24, 0.01));
          final tabsBottom =
              tester.getRect(find.byKey(const Key('budget_tab_budget'))).bottom;
          expect(tabsBottom, lessThanOrEqualTo(rowRect.top));
          expect(tester.takeException(), isNull);
        } else {
          expect(find.byKey(const Key('budget_wide_layout')), findsNothing);
          expect(find.byKey(const Key('budget_pane_budget')), findsNothing);
          expect(find.byKey(const Key('budget_pane_savings')), findsNothing);
          expect(
            tester.getRect(find.byKey(const Key('budget_general_card'))).left,
            closeTo(18, 0.01),
          );
          expect(find.byKey(const Key('budget_goal_card')), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}
