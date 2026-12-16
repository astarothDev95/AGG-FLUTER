import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/home/presentation/pages/home_page.dart';
import 'package:agg/features/home/presentation/view_models/home_view_model.dart';
import 'package:agg/features/home/presentation/widgets/balance_card.dart';
import 'package:agg/features/home/presentation/widgets/category_spending_card.dart';
import 'package:agg/features/home/presentation/widgets/month_metrics_row.dart';
import 'package:agg/features/home/presentation/widgets/month_summary_card.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../doubles/home_doubles.dart';
import '../../doubles/home_ui_fixture.dart';

HomeViewModel _loadedViewModel() => buildHomeViewModel(
      movements: FakeRemoteMovementRepository()
        ..movements.addAll(<RegisteredMovement>[
          homeMovement(
            id: 'm1',
            type: CategoryType.income,
            cents: 100000,
            categoryId: 'salary',
            date: DateTime(2026, 5, 2),
          ),
          homeMovement(
            id: 'm2',
            type: CategoryType.expense,
            cents: 15000,
            categoryId: 'food',
            date: DateTime(2026, 5, 10),
          ),
        ]),
      categories: FakeCategoryRepository()
        ..categories.addAll(<Category>[
          homeCategory(id: 'food', name: 'Comida'),
          homeCategory(
            id: 'salary',
            name: 'Sueldo',
            type: CategoryType.income,
            iconKey: CategoryIcon.salary,
          ),
        ]),
    );

Widget _app(HomeViewModel viewModel, ThemeData theme) =>
    ChangeNotifierProvider<HomeViewModel>.value(
      value: viewModel,
      child: MaterialApp(
        theme: theme,
        home: HomePage(
          greetingName: 'Danny',
          onProfileTap: () {},
          onSeeAll: () {},
        ),
      ),
    );

Future<void> _pumpAt(
  WidgetTester tester,
  HomeViewModel viewModel,
  ThemeData theme,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(viewModel, theme));
  await tester.pumpAndSettle();
}

void main() {
  final sizes = <Size>[
    const Size(360, 780),
    const Size(780, 360),
    const Size(1024, 768),
    const Size(1280, 800),
  ];
  final themes = <String, ThemeData>{
    'claro': AggTheme.light(),
    'oscuro': AggTheme.dark(),
  };

  for (final themeEntry in themes.entries) {
    for (final size in sizes) {
      final label = '${themeEntry.key} ${size.width.toInt()}x${size.height.toInt()}';
      testWidgets('$label: sin desbordes y paneles correctos', (tester) async {
        final viewModel = _loadedViewModel();
        addTearDown(viewModel.dispose);
        await _pumpAt(tester, viewModel, themeEntry.value, size);
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('home_header')), findsOneWidget);
        expect(find.text('Balance actual'), findsOneWidget);
        expect(find.text('Gastos por categoría'), findsOneWidget);
        expect(find.text('Resumen del mes'), findsOneWidget);

        if (size.width >= 600) {
          expect(find.byKey(const Key('home_wide_panes')), findsOneWidget);
          final row = tester.widget<Row>(
            find.byKey(const Key('home_wide_panes')),
          );
          expect(row.children, hasLength(3));
          expect(row.children[0], isA<Expanded>());
          final gap = row.children[1] as SizedBox;
          expect(gap.width, 24);
          expect(row.children[2], isA<Expanded>());

          final left = find.byKey(const Key('home_wide_left_pane'));
          final right = find.byKey(const Key('home_wide_right_pane'));
          expect(left, findsOneWidget);
          expect(right, findsOneWidget);
          expect(
            find.descendant(
              of: left,
              matching: find.byType(SingleChildScrollView),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: right,
              matching: find.byType(SingleChildScrollView),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(of: left, matching: find.byType(BalanceCard)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: left, matching: find.byType(MonthMetricsRow)),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: right,
              matching: find.byType(CategorySpendingCard),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(of: right, matching: find.byType(MonthSummaryCard)),
            findsOneWidget,
          );
          expect(
            tester.getSize(find.byKey(const Key('home_header'))).width,
            size.width - 48,
          );
          final headerBottom = tester
              .getBottomLeft(find.byKey(const Key('home_header')))
              .dy;
          final panesTop = tester
              .getTopLeft(find.byKey(const Key('home_wide_panes')))
              .dy;
          expect(panesTop, greaterThanOrEqualTo(headerBottom));
        } else {
          expect(find.byKey(const Key('home_wide_panes')), findsNothing);
          expect(find.byType(SingleChildScrollView), findsOneWidget);
          expect(
            tester.getSize(find.byKey(const Key('home_header'))).width,
            size.width - 36,
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
