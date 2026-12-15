import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/history_doubles.dart';
import 'history_page_harness.dart';

HistoryPageHarness _seededHarness() {
  final harness = HistoryPageHarness();
  harness.data.categoryRepository.categories.addAll(<Category>[
    historyCategory(id: 'food', name: 'Comida'),
    historyCategory(
      id: 'salary',
      name: 'Sueldo',
      type: CategoryType.income,
      iconKey: CategoryIcon.salary,
    ),
  ]);
  harness.data.accountRepository.accounts
      .add(historyAccount(id: 'a1', name: 'Efectivo'));
  harness.data.movementRepository.movements.addAll(<RegisteredMovement>[
    historyMovement(
      id: 'm1',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 1500,
      description: 'Almuerzo',
      date: DateTime(2025, 12, 3),
    ),
    historyMovement(
      id: 'm2',
      categoryId: 'salary',
      type: CategoryType.income,
      cents: 100000,
      description: 'Aguinaldo',
      date: DateTime(2025, 12, 20),
    ),
  ]);
  return harness;
}

void main() {
  testWidgets(
      'píldoras filtran por tipo y «Limpiar filtros» sólo aparece con filtro',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);

    expect(find.byKey(const Key('history_clear_filters')), findsNothing);

    await tester.tap(find.byKey(const Key('history_type_expense')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
    expect(find.byKey(const Key('history_row_m2')), findsNothing);
    expect(find.byKey(const Key('history_clear_filters')), findsOneWidget);

    await tester.tap(find.byKey(const Key('history_type_income')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m2')), findsOneWidget);
    expect(find.byKey(const Key('history_row_m1')), findsNothing);

    await tester.tap(find.byKey(const Key('history_clear_filters')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
    expect(find.byKey(const Key('history_row_m2')), findsOneWidget);
    expect(find.byKey(const Key('history_clear_filters')), findsNothing);
  });

  testWidgets(
      'el diálogo de categoría lista ambos tipos y «Todas las categorías»',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);

    await tester.tap(find.byKey(const Key('history_category_filter_icon')));
    await tester.pumpAndSettle();
    expect(find.text('Todas las categorías'), findsOneWidget);
    expect(find.text('Comida'), findsOneWidget);
    expect(find.text('Sueldo'), findsOneWidget);

    await tester.tap(find.byKey(const Key('history_category_option_food')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
    expect(find.byKey(const Key('history_row_m2')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('history_category_filter')),
        matching: find.text('Comida'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('history_clear_filters')), findsOneWidget);

    await tester.tap(find.byKey(const Key('history_category_filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history_category_all')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
    expect(find.byKey(const Key('history_row_m2')), findsOneWidget);
  });

  testWidgets(
      'vacío con filtros y rango de fechas válido e inválido con aviso',
      (tester) async {
    final harness = _seededHarness();
    await pumpHistory(tester, harness);
    final viewModel = historyViewModel(tester);

    await tester.tap(find.byKey(const Key('history_type_income')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history_category_filter_icon')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history_category_option_food')));
    await tester.pumpAndSettle();
    expect(
      find.text('No hay transacciones para estos filtros.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('history_clear_filters')));
    await tester.pumpAndSettle();

    expect(
      viewModel.setDateRange(DateTime(2025, 12, 20), DateTime(2025, 12, 20)),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(find.text('20/12 — 20/12'), findsOneWidget);
    expect(find.byKey(const Key('history_row_m2')), findsOneWidget);
    expect(find.byKey(const Key('history_row_m1')), findsNothing);

    expect(
      viewModel.setDateRange(DateTime(2025, 12, 21), DateTime(2025, 12, 20)),
      isFalse,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('La fecha inicial no puede ser posterior a la final.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('history_date_filter')));
    await tester.pumpAndSettle();
    expect(find.text('Elegí un rango de fechas'), findsWidgets);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  });
}
