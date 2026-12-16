import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/use_cases/build_dashboard_use_case.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/home/presentation/pages/home_page.dart';
import 'package:agg/features/home/presentation/view_models/home_view_model.dart';
import 'package:agg/features/home/presentation/widgets/category_badge.dart';
import 'package:agg/features/home/presentation/widgets/category_spending_card.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../doubles/home_doubles.dart';
import '../../doubles/home_ui_fixture.dart';

final Map<String, Category> _longCategories = <String, Category>{
  'fun': homeCategory(
    id: 'fun',
    name: 'Entretenimiento',
    iconKey: CategoryIcon.entertainment,
    colour: 0xFF7E57C2,
  ),
  'super': homeCategory(
    id: 'super',
    name: 'Supermercado',
    iconKey: CategoryIcon.shopping,
    colour: 0xFF42A5F5,
  ),
  'food': homeCategory(id: 'food', name: 'Comida', colour: 0xFFF5A623),
  'transport': homeCategory(
    id: 'transport',
    name: 'Transporte',
    iconKey: CategoryIcon.transport,
    colour: 0xFF26A69A,
  ),
  'health': homeCategory(
    id: 'health',
    name: 'Salud',
    iconKey: CategoryIcon.health,
    colour: 0xFFEF5350,
  ),
  'services': homeCategory(
    id: 'services',
    name: 'Servicios',
    iconKey: CategoryIcon.services,
    colour: 0xFFAB47BC,
  ),
  'salary': homeCategory(
    id: 'salary',
    name: 'Salario',
    type: CategoryType.income,
    iconKey: CategoryIcon.salary,
  ),
};

const List<(String, int)> _longExpenses = <(String, int)>[
  ('fun', 1234567), // $12,345.67
  ('super', 987654), // $9,876.54
  ('food', 500000),
  ('transport', 250000),
  ('health', 100000),
  ('services', 50000),
];

List<FinanceTransaction> _longFinanceTransactions() => <FinanceTransaction>[
      for (final (categoryId, cents) in _longExpenses)
        FinanceTransaction(
          type: FinanceTransactionType.expense,
          amount: Money.fromCents(cents),
          categoryId: categoryId,
          date: DateTime(2026, 5, 5),
        ),
    ];

final _longSnapshot = BuildDashboardUseCase()(
  _longFinanceTransactions(),
  month: DateTime(2026, 5, 20),
);

HomeViewModel _longViewModel() => buildHomeViewModel(
      movements: FakeRemoteMovementRepository()
        ..movements.addAll(<RegisteredMovement>[
          homeMovement(
            id: 'income',
            type: CategoryType.income,
            cents: 5000000,
            categoryId: 'salary',
            date: DateTime(2026, 5, 2),
          ),
          for (var i = 0; i < _longExpenses.length; i++)
            homeMovement(
              id: 'expense-$i',
              type: CategoryType.expense,
              cents: _longExpenses[i].$2,
              categoryId: _longExpenses[i].$1,
              date: DateTime(2026, 5, 5),
            ),
        ]),
      categories: FakeCategoryRepository()
        ..categories.addAll(_longCategories.values),
    );

void main() {
  final themes = <String, ThemeData>{
    'claro': AggTheme.light(),
    'oscuro': AggTheme.dark(),
  };
  final sizes = <Size>[
    const Size(800, 600),
    const Size(780, 360),
    const Size(1024, 768),
    const Size(1280, 800),
  ];

  for (final themeEntry in themes.entries) {
    testWidgets(
        'leyenda del Home ${themeEntry.key}: nombres largos e importes grandes sin desbordes',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: themeEntry.value,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 328,
                child: CategorySpendingCard(
                  snapshot: _longSnapshot,
                  categories: _longCategories,
                  amountsVisible: true,
                  onSeeAll: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Entretenimiento'), findsOneWidget);
      expect(find.text('Supermercado'), findsOneWidget);
      expect(find.text(r'$12,345.67'), findsOneWidget);
      expect(find.text(r'$9,876.54'), findsOneWidget);
      final badges = find.byType(HomeCategoryBadge);
      expect(badges, findsNWidgets(4));
      for (final badge in tester.widgetList<HomeCategoryBadge>(badges)) {
        expect(badge.size, 30);
      }
      final firstBadgeSize = tester.getSize(badges.first);
      expect(firstBadgeSize, const Size(30, 30));
      expect(tester.takeException(), isNull);
    });

    for (final size in sizes) {
      final label =
          '${themeEntry.key} ${size.width.toInt()}x${size.height.toInt()}';
      testWidgets(
          'Home ancho $label con 6 categorías y montos grandes sin desbordes',
          (tester) async {
        final viewModel = _longViewModel();
        addTearDown(viewModel.dispose);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ChangeNotifierProvider<HomeViewModel>.value(
            value: viewModel,
            child: MaterialApp(
              theme: themeEntry.value,
              home: HomePage(
                greetingName: 'Danny',
                onProfileTap: () {},
                onSeeAll: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('home_wide_panes')), findsOneWidget);
        expect(find.text('Entretenimiento'), findsOneWidget);
        expect(find.text('Supermercado'), findsOneWidget);
        expect(find.text(r'$12,345.67'), findsOneWidget);
        expect(find.text(r'$9,876.54'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
