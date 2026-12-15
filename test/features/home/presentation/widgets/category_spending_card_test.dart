import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/models/dashboard_snapshot.dart';
import 'package:agg/features/finance/domain/use_cases/build_dashboard_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/home/presentation/widgets/category_spending_card.dart';
import 'package:agg/features/home/presentation/widgets/spending_donut_painter.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../doubles/home_ui_fixture.dart';

final _categories = <String, Category>{
  'food': homeCategory(id: 'food', name: 'Comida', colour: 0xFFF5A623),
  'transport': homeCategory(
    id: 'transport',
    name: 'Transporte',
    iconKey: CategoryIcon.transport,
    colour: 0xFF42A5F5,
  ),
  'fun': homeCategory(
    id: 'fun',
    name: 'Ocio',
    iconKey: CategoryIcon.entertainment,
    colour: 0xFF7E57C2,
  ),
  'health': homeCategory(
    id: 'health',
    name: 'Salud',
    iconKey: CategoryIcon.health,
    colour: 0xFFEF5350,
  ),
  'other': homeCategory(
    id: 'other',
    name: 'Otros',
    iconKey: CategoryIcon.other,
    colour: 0xFF90A4AE,
  ),
};

FinanceTransaction _expense(String categoryId, int cents) => FinanceTransaction(
      type: FinanceTransactionType.expense,
      amount: Money.fromCents(cents),
      categoryId: categoryId,
      date: DateTime(2026, 5, 5),
    );

final _snapshot = BuildDashboardUseCase()(
  <FinanceTransaction>[
    _expense('food', 5000),
    _expense('transport', 2500),
    _expense('fun', 1500),
    _expense('health', 700),
    _expense('other', 300),
  ],
  month: DateTime(2026, 5, 20),
);

Widget _app({
  required DashboardSnapshot snapshot,
  required bool visible,
  VoidCallback? onSeeAll,
}) =>
    MaterialApp(
      theme: AggTheme.light(),
      home: Scaffold(
        body: CategorySpendingCard(
          snapshot: snapshot,
          categories: _categories,
          amountsVisible: visible,
          onSeeAll: onSeeAll ?? () {},
        ),
      ),
    );

void main() {
  testWidgets('donut de todas las categorías y leyenda del top 4',
      (tester) async {
    var seeAll = 0;
    await tester.pumpWidget(
      _app(snapshot: _snapshot, visible: true, onSeeAll: () => seeAll++),
    );

    expect(find.text('Gastos por categoría'), findsOneWidget);
    expect(find.text('Ver más'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text(r'$100.00'), findsOneWidget);

    final seeAllButton = find.text('Ver más');
    await tester.tap(seeAllButton);
    await tester.pump();
    expect(seeAll, 1);

    for (final name in <String>['Comida', 'Transporte', 'Ocio', 'Salud']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Otros'), findsNothing);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('15%'), findsOneWidget);
    expect(find.text('7%'), findsOneWidget);
    expect(find.text(r'$50.00'), findsOneWidget);
    expect(find.text(r'$7.00'), findsOneWidget);

    final donut = tester.widget<CustomPaint>(
      find.byKey(const Key('home_spending_donut')),
    );
    final painter = donut.painter! as SpendingDonutPainter;
    expect(painter.slices, hasLength(5));
    expect(painter.slices.first.categoryId, 'food');
    expect(painter.colors['food'], const Color(0xFFF5A623));
  });

  testWidgets('estado vacío sin gastos del mes', (tester) async {
    final empty = BuildDashboardUseCase()(
      const <FinanceTransaction>[],
      month: DateTime(2026, 5, 20),
    );
    await tester.pumpWidget(_app(snapshot: empty, visible: true));

    expect(find.text('Gastos por categoría'), findsOneWidget);
    expect(find.text('Ver más'), findsOneWidget);
    expect(find.text('Aún no hay gastos este mes'), findsOneWidget);
    expect(find.byKey(const Key('home_spending_donut')), findsNothing);
  });

  testWidgets('importes ocultos enmascaran el total y la leyenda',
      (tester) async {
    await tester.pumpWidget(_app(snapshot: _snapshot, visible: false));

    expect(find.text('••••'), findsNWidgets(5));
    expect(find.textContaining(r'$'), findsNothing);
    expect(find.text('50%'), findsOneWidget);
  });
}
