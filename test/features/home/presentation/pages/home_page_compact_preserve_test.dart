import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/home/presentation/pages/home_page.dart';
import 'package:agg/features/home/presentation/view_models/home_view_model.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../doubles/home_doubles.dart';
import '../../doubles/home_ui_fixture.dart';

Future<void> _pumpCompact(
  WidgetTester tester,
  HomeViewModel viewModel,
  ThemeData theme,
) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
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
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('compacto 360x780: error conserva el ancho y Reintentar',
      (tester) async {
    final movements = FakeRemoteMovementRepository()
      ..getAllResponses.addAll(<Object>[
        const RemoteFailure(RemoteFailure.unreachableMessage),
        <RegisteredMovement>[
          homeMovement(
            id: 'm1',
            type: CategoryType.expense,
            cents: 1500,
            categoryId: 'food',
            date: DateTime(2026, 5, 2),
          ),
        ],
      ]);
    final viewModel = buildHomeViewModel(
      movements: movements,
      categories: FakeCategoryRepository()
        ..categories.add(homeCategory(id: 'food', name: 'Comida')),
    );
    addTearDown(viewModel.dispose);

    await _pumpCompact(tester, viewModel, AggTheme.light());
    expect(tester.takeException(), isNull);
    expect(viewModel.status, HomeStatus.error);
    expect(find.byKey(const Key('home_wide_panes')), findsNothing);
    final error = find.byKey(const Key('home_error'));
    expect(error, findsOneWidget);
    expect(tester.getSize(error).width, 360 - 36);
    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(viewModel.status, HomeStatus.data);
    expect(find.text('Balance actual'), findsOneWidget);
  });

  testWidgets('compacto 360x780 oscuro: vacío mantiene una sola columna',
      (tester) async {
    final viewModel = buildHomeViewModel(
      movements: FakeRemoteMovementRepository(),
      categories: FakeCategoryRepository(),
    );
    addTearDown(viewModel.dispose);

    await _pumpCompact(tester, viewModel, AggTheme.dark());
    expect(tester.takeException(), isNull);
    expect(viewModel.status, HomeStatus.empty);
    expect(find.byKey(const Key('home_wide_panes')), findsNothing);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('home_header'))).width,
      360 - 36,
    );
    expect(find.text('Aún no hay gastos este mes'), findsOneWidget);
    expect(find.text(r'$0.00'), findsNWidgets(3));
  });
}
