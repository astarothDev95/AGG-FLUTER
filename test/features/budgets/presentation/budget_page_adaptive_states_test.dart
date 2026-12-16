import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/budgets/presentation/view_models/budget_messages.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'budget_fixtures.dart';
import 'budget_page_harness.dart';

void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _seedEmpty(BudgetPageHarness harness) {
  final now = DateTime.now();
  harness.data.categoryRepository.categories
      .add(budgetCategory(id: 'food', name: 'Comida'));
  harness.data.movementRepository.movements.add(
    budgetMovement(
      id: 'm1',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 1500,
      date: DateTime(now.year, now.month, 2),
    ),
  );
}

void main() {
  testWidgets('en ancho la carga mantiene paneles y estado vacío',
      (tester) async {
    final harness = BudgetPageHarness();
    _seedEmpty(harness);
    _setSize(tester, const Size(1024, 768));
    final gate = Completer<void>();
    harness.data.budgetRepository.getAllGate = gate;

    await pumpBudget(
      tester,
      harness,
      theme: AggTheme.light(),
      settle: false,
    );
    expect(find.byKey(const Key('budget_loading')), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    final left = find.byKey(const Key('budget_pane_budget'));
    final right = find.byKey(const Key('budget_pane_savings'));
    expect(left, findsOneWidget);
    expect(right, findsOneWidget);
    expect(
      find.descendant(
        of: left,
        matching: find.byKey(const Key('budget_categories_empty')),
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
        of: right,
        matching: find.byKey(const Key('budget_goal_card')),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('en ancho el error muestra Reintentar y recupera los paneles',
      (tester) async {
    final harness = BudgetPageHarness();
    harness.data.budgetRepository.getAllFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    harness.data.budgetRepository.budgets.add(
      budget(id: 'b-general', cents: 50000),
    );
    _setSize(tester, const Size(780, 360));
    await pumpBudget(tester, harness, theme: AggTheme.dark());

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.byKey(const Key('budget_retry_button')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('budget_retry_button')));
    await tester.pumpAndSettle();

    expect(harness.data.budgetRepository.getAllCalls, 2);
    expect(find.byKey(const Key('budget_wide_layout')), findsOneWidget);
    expect(find.byKey(const Key('budget_pane_budget')), findsOneWidget);
    expect(find.byKey(const Key('budget_pane_savings')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('budget_pane_budget')),
        matching: find.text(BudgetMessages.generalTitle),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
