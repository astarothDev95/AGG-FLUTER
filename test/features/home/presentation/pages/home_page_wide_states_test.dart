import 'dart:async';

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

Widget _app(HomeViewModel viewModel) =>
    ChangeNotifierProvider<HomeViewModel>.value(
      value: viewModel,
      child: MaterialApp(
        theme: AggTheme.light(),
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
  Size size, {
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(viewModel));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

void main() {
  testWidgets('ancho: carga y luego paneles con datos', (tester) async {
    final gate = Completer<void>();
    final movements = FakeRemoteMovementRepository()
      ..gate = gate
      ..movements.addAll(<RegisteredMovement>[
        homeMovement(
          id: 'm1',
          type: CategoryType.income,
          cents: 100000,
          categoryId: 'salary',
          date: DateTime(2026, 5, 2),
        ),
      ]);
    final categories = FakeCategoryRepository()
      ..categories.add(homeCategory(
        id: 'salary',
        name: 'Sueldo',
        type: CategoryType.income,
        iconKey: CategoryIcon.salary,
      ));
    final viewModel = buildHomeViewModel(
      movements: movements,
      categories: categories,
    );
    addTearDown(viewModel.dispose);

    await _pumpAt(tester, viewModel, const Size(1024, 768), settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Hola, Danny 👋'), findsOneWidget);
    expect(find.byKey(const Key('home_wide_panes')), findsNothing);
    expect(tester.takeException(), isNull);

    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('home_wide_panes')), findsOneWidget);
    expect(find.text('Balance actual'), findsOneWidget);
    expect(find.text(r'$1,000.00'), findsNWidgets(2));
  });

  testWidgets('ancho: vacío conserva los dos paneles y el mensaje vacío',
      (tester) async {
    final viewModel = buildHomeViewModel(
      movements: FakeRemoteMovementRepository(),
      categories: FakeCategoryRepository(),
    );
    addTearDown(viewModel.dispose);

    await _pumpAt(tester, viewModel, const Size(1280, 800));
    expect(tester.takeException(), isNull);
    expect(viewModel.status, HomeStatus.empty);
    expect(find.byKey(const Key('home_wide_panes')), findsOneWidget);
    expect(find.text('Aún no hay gastos este mes'), findsOneWidget);
    expect(find.text(r'$0.00'), findsNWidgets(3));
    expect(
      find.text('Sin gastos del mes anterior para comparar.'),
      findsOneWidget,
    );
  });

  testWidgets('ancho: error centrado, Reintentar recarga y muestra paneles',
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
    final categories = FakeCategoryRepository()
      ..categories.add(homeCategory(id: 'food', name: 'Comida'));
    final viewModel = buildHomeViewModel(
      movements: movements,
      categories: categories,
    );
    addTearDown(viewModel.dispose);

    await _pumpAt(tester, viewModel, const Size(1280, 800));
    expect(tester.takeException(), isNull);
    expect(viewModel.status, HomeStatus.error);
    expect(find.byKey(const Key('home_wide_panes')), findsNothing);
    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    final error = find.byKey(const Key('home_error'));
    expect(error, findsOneWidget);
    expect(tester.getCenter(error).dx, closeTo(640, 1));

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(viewModel.status, HomeStatus.data);
    expect(movements.getAllCalls, 2);
    expect(find.byKey(const Key('home_wide_panes')), findsOneWidget);
    expect(find.text('Balance actual'), findsOneWidget);
  });
}
