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

Widget _app(
  HomeViewModel viewModel, {
  ThemeData? theme,
  VoidCallback? onProfileTap,
  VoidCallback? onSeeAll,
}) =>
    ChangeNotifierProvider<HomeViewModel>.value(
      value: viewModel,
      child: MaterialApp(
        theme: theme ?? AggTheme.light(),
        home: HomePage(
          greetingName: 'Danny',
          onProfileTap: onProfileTap ?? () {},
          onSeeAll: onSeeAll ?? () {},
        ),
      ),
    );

void main() {
  testWidgets('el ojo oculta todos los importes y los vuelve a mostrar',
      (tester) async {
    final viewModel = _loadedViewModel();
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();
    expect(find.textContaining(r'$'), findsWidgets);

    await tester.tap(find.byKey(const Key('home_toggle_amounts')));
    await tester.pumpAndSettle();

    expect(viewModel.amountsVisible, isFalse);
    expect(find.text('••••'), findsNWidgets(5));
    expect(find.textContaining(r'$'), findsNothing);

    await tester.tap(find.byKey(const Key('home_toggle_amounts')));
    await tester.pumpAndSettle();

    expect(viewModel.amountsVisible, isTrue);
    expect(find.text(r'$850.00'), findsOneWidget);
  });

  testWidgets('los callbacks de perfil y Ver más llegan a la página',
      (tester) async {
    var profileTaps = 0;
    var seeAllTaps = 0;
    final viewModel = _loadedViewModel();
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(
      _app(
        viewModel,
        onProfileTap: () => profileTaps++,
        onSeeAll: () => seeAllTaps++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home_profile_button')));
    await tester.pump();
    await tester.tap(find.text('Ver más'));
    await tester.pump();

    expect(profileTaps, 1);
    expect(seeAllTaps, 1);
  });

  testWidgets('modo oscuro: los títulos usan el color onSurface',
      (tester) async {
    final dark = AggTheme.dark();
    final viewModel = _loadedViewModel();
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(_app(viewModel, theme: dark));
    await tester.pumpAndSettle();

    for (final heading in <String>[
      'AGG',
      'Gastos por categoría',
      'Resumen del mes',
    ]) {
      final text = tester.widget<Text>(find.text(heading));
      expect(text.style?.color, dark.colorScheme.onSurface, reason: heading);
    }
  });
}
