import 'package:agg/features/budgets/presentation/pages/budget_page.dart';
import 'package:agg/features/budgets/presentation/use_cases/load_budget_page_data_use_case.dart';
import 'package:agg/features/budgets/presentation/use_cases/save_budget_limit_use_case.dart';
import 'package:agg/features/budgets/presentation/use_cases/save_savings_goal_use_case.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'budgets_doubles.dart';

/// Monta la página real del presupuesto sobre dobles escritos a mano (S17).
class BudgetPageHarness {
  final BudgetHarness data = BudgetHarness();

  Widget app({ThemeData? theme, Listenable? refreshListenable}) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        Provider<LoadBudgetPageDataUseCase>.value(value: data.loadUseCase),
        Provider<SaveBudgetLimitUseCase>.value(value: data.saveBudgetUseCase),
        Provider<SaveSavingsGoalUseCase>.value(value: data.saveGoalUseCase),
      ],
      child: MaterialApp(
        theme: theme ?? AggTheme.light(),
        home: BudgetPage(refreshListenable: refreshListenable),
      ),
    );
  }
}

Future<void> pumpBudget(
  WidgetTester tester,
  BudgetPageHarness harness, {
  ThemeData? theme,
  bool settle = true,
  Listenable? refreshListenable,
}) async {
  await tester.pumpWidget(
    harness.app(theme: theme, refreshListenable: refreshListenable),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}
