import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'budget_fixtures.dart';
import 'budget_page_harness.dart';

void _seedCategories(BudgetPageHarness harness) {
  harness.data.categoryRepository.categories.addAll(<Category>[
    budgetCategory(id: 'food', name: 'Comida'),
    budgetCategory(
      id: 'transport',
      name: 'Transporte',
      iconKey: CategoryIcon.transport,
    ),
    budgetCategory(
      id: 'salary',
      name: 'Sueldo',
      type: CategoryType.income,
      iconKey: CategoryIcon.salary,
    ),
  ]);
}

void main() {
  testWidgets(
      'Añadir límite abre el diálogo, sólo ofrece egresos y guarda la '
      'categoría elegida sin duplicados', (tester) async {
    final harness = BudgetPageHarness();
    _seedCategories(harness);
    await pumpBudget(tester, harness);

    await tester.tap(find.byKey(const Key('budget_add_category')));
    await tester.pumpAndSettle();
    expect(find.text('Configurar presupuesto'), findsOneWidget);
    expect(find.byKey(const Key('budget_limit_input')), findsOneWidget);
    expect(find.text('Ingresá un importe válido mayor que cero.'), findsNothing);

    await tester.tap(find.byKey(const Key('budget_category_dropdown')));
    await tester.pumpAndSettle();
    expect(find.text('Presupuesto general'), findsWidgets);
    expect(find.text('Comida'), findsOneWidget);
    expect(find.text('Transporte'), findsOneWidget);
    expect(find.text('Sueldo'), findsNothing);
    await tester.tap(find.text('Comida'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('budget_limit_input')),
      '150,25',
    );
    await tester.tap(find.byKey(const Key('budget_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Configurar presupuesto'), findsNothing);
    expect(find.byKey(const Key('budget_category_row_food')), findsOneWidget);
    expect(find.text(r'$0.00 de $150.25'), findsOneWidget);
    expect(harness.data.budgetRepository.upsertCalls, hasLength(1));
    expect(harness.data.budgetRepository.upsertCalls.single,
        (categoryId: 'food', limit: const Money.fromCents(15025)));
    expect(
      harness.data.budgetRepository.budgets
          .where((budget) => budget.categoryId == 'food'),
      hasLength(1),
    );
  });

  testWidgets(
      'la validación del límite no aparece antes de guardar, se muestra '
      'exacta y se limpia al editar; guardar el general actualiza la tarjeta',
      (tester) async {
    final harness = BudgetPageHarness();
    harness.data.categoryRepository.categories
        .add(budgetCategory(id: 'food', name: 'Comida'));
    harness.data.budgetRepository.budgets
        .add(budget(id: 'b-general', cents: 50000));
    await pumpBudget(tester, harness);

    await tester.tap(find.byKey(const Key('budget_general_edit')));
    await tester.pumpAndSettle();
    expect(find.text('Configurar presupuesto'), findsOneWidget);
    expect(find.text('Ingresá un importe válido mayor que cero.'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('budget_limit_input')),
      '0',
    );
    await tester.tap(find.byKey(const Key('budget_save_button')));
    await tester.pumpAndSettle();
    expect(find.text('Ingresá un importe válido mayor que cero.'),
        findsOneWidget);
    expect(find.text('Configurar presupuesto'), findsOneWidget);
    expect(harness.data.budgetRepository.upsertCalls, isEmpty);

    await tester.enterText(
      find.byKey(const Key('budget_limit_input')),
      '250,5',
    );
    await tester.pump();
    expect(find.text('Ingresá un importe válido mayor que cero.'), findsNothing);

    await tester.tap(find.byKey(const Key('budget_save_button')));
    await tester.pumpAndSettle();
    expect(find.text('Configurar presupuesto'), findsNothing);
    expect(find.text(r'$250.50'), findsWidgets);
    expect(harness.data.budgetRepository.upsertCalls.single,
        (categoryId: null, limit: const Money.fromCents(25050)));
  });

  testWidgets(
      'editar un límite de categoría conserva el borrador y un fallo al '
      'guardar muestra el error sin cerrar el diálogo', (tester) async {
    final harness = BudgetPageHarness();
    harness.data.categoryRepository.categories
        .add(budgetCategory(id: 'food', name: 'Comida'));
    harness.data.budgetRepository.budgets.addAll(<Budget>[
      budget(id: 'b-general', cents: 50000),
      budget(id: 'b-food', categoryId: 'food', cents: 10000),
    ]);
    harness.data.budgetRepository.upsertFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );
    await pumpBudget(tester, harness);

    await tester.tap(find.byKey(const Key('budget_category_edit_food')));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(
      find.byKey(const Key('budget_limit_input')),
    );
    expect(field.controller?.text, '100.00');
    expect(find.text('Comida'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('budget_limit_input')),
      '200',
    );
    await tester.tap(find.byKey(const Key('budget_save_button')));
    await tester.pumpAndSettle();

    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.text('Configurar presupuesto'), findsOneWidget);
    expect(harness.data.budgetRepository.upsertCalls.single,
        (categoryId: 'food', limit: const Money.fromCents(20000)));

    await tester.tap(find.byKey(const Key('budget_cancel_button')));
    await tester.pumpAndSettle();
    expect(find.text('Configurar presupuesto'), findsNothing);
    expect(find.text(r'$0.00 de $100.00'), findsOneWidget);
    expect(find.text('0%'), findsNWidgets(2));
  });
}
