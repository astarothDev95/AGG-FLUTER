import 'package:agg/features/more/presentation/pages/categories_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../doubles/adaptive_more_helpers.dart';

Color? _tileColor(WidgetTester tester, String key) {
  return tester
      .widget<ListTile>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(ListTile),
        ),
      )
      .tileColor;
}

void main() {
  testWidgets(
      'a 1024x768 el resumen embebido es compacto y el menú cambia el panel '
      'en sitio sin navegar ni flecha de vuelta', (tester) async {
    await pumpAdaptiveMore(
      tester,
      size: const Size(1024, 768),
      location: '/mas',
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('summary_compact_layout')), findsOneWidget);
    expect(find.byKey(const Key('summary_wide_layout')), findsNothing);
    expect(find.byKey(const Key('summary_previous_month_button')),
        findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    final scheme = Theme.of(tester.element(find.byType(Scaffold).first))
        .colorScheme;
    expect(_tileColor(tester, 'more_summary_item'), scheme.primaryContainer);
    expect(_tileColor(tester, 'more_categories_item'), isNull);

    await tester.tap(find.byKey(const Key('more_categories_item')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.widgetWithText(AppBar, 'Categorías'), findsOneWidget);
    expect(find.byKey(const Key('categories_add_button')), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(currentLocation(tester), '/mas');
    expect(_tileColor(tester, 'more_categories_item'), scheme.primaryContainer);
    expect(_tileColor(tester, 'more_summary_item'), isNull);

    await tester.tap(find.byKey(const Key('more_accounts_item')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.widgetWithText(AppBar, 'Cuentas'), findsOneWidget);
    expect(find.text('Efectivo'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(currentLocation(tester), '/mas');
    expect(_tileColor(tester, 'more_accounts_item'), scheme.primaryContainer);

    await tester.tap(find.byKey(const Key('more_summary_item')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.widgetWithText(AppBar, 'Resumen mensual'), findsOneWidget);
    expect(find.byKey(const Key('summary_compact_layout')), findsOneWidget);
    expect(currentLocation(tester), '/mas');
    expect(_tileColor(tester, 'more_summary_item'), scheme.primaryContainer);
  });

  testWidgets('a 360x780 el menú sigue abriendo las páginas por navegación',
      (tester) async {
    await pumpAdaptiveMore(
      tester,
      size: const Size(360, 780),
      location: '/mas',
    );
    expect(find.byKey(const Key('more_wide_layout')), findsNothing);

    await tester.tap(find.byKey(const Key('more_categories_item')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      GoRouterState.of(tester.element(find.byType(CategoriesPage))).uri.path,
      '/mas/categorias',
    );
    expect(find.widgetWithText(AppBar, 'Categorías'), findsOneWidget);
  });
}
