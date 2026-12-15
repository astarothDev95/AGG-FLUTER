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

Widget _app(HomeViewModel viewModel) => ChangeNotifierProvider<HomeViewModel>.value(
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

void main() {
  testWidgets('muestra carga y luego los datos del tablero', (tester) async {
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
        homeMovement(
          id: 'm2',
          type: CategoryType.expense,
          cents: 15000,
          categoryId: 'food',
          date: DateTime(2026, 5, 10),
        ),
      ]);
    final categories = FakeCategoryRepository()
      ..categories.addAll(<Category>[
        homeCategory(id: 'food', name: 'Comida'),
        homeCategory(
          id: 'salary',
          name: 'Sueldo',
          type: CategoryType.income,
          iconKey: CategoryIcon.salary,
        ),
      ]);
    final viewModel = buildHomeViewModel(
      movements: movements,
      categories: categories,
    );
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(_app(viewModel));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Hola, Danny 👋'), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    expect(viewModel.status, HomeStatus.data);
    expect(find.text('Balance actual'), findsOneWidget);
    expect(find.text(r'$850.00'), findsOneWidget);
    expect(find.text(r'$1,000.00'), findsOneWidget);
    expect(find.text(r'$150.00'), findsWidgets);
    expect(find.text('Gastos por categoría'), findsOneWidget);
    expect(
      find.text('Has gastado lo mismo que el mes anterior.'),
      findsNothing,
    );
    expect(
      find.text('Sin gastos del mes anterior para comparar.'),
      findsOneWidget,
    );
  });

  testWidgets('estado vacío muestra ceros y el vacío de categorías',
      (tester) async {
    final viewModel = buildHomeViewModel(
      movements: FakeRemoteMovementRepository(),
      categories: FakeCategoryRepository(),
    );
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();

    expect(viewModel.status, HomeStatus.empty);
    expect(find.text('Aún no hay gastos este mes'), findsOneWidget);
    expect(find.text(r'$0.00'), findsNWidgets(3));
    expect(
      find.text('Sin gastos del mes anterior para comparar.'),
      findsOneWidget,
    );
  });

  testWidgets('error muestra el mensaje y Reintentar vuelve a cargar',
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

    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();

    expect(viewModel.status, HomeStatus.error);
    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(viewModel.status, HomeStatus.data);
    expect(movements.getAllCalls, 2);
    expect(find.text('Balance actual'), findsOneWidget);
  });
}
