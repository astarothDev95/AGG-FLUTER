import 'package:agg/features/shell/presentation/widgets/shell_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'adaptive_shell_helpers.dart';

void main() {
  testWidgets('el «+» del riel abre el formulario de nueva transacción',
      (tester) async {
    await pumpAdaptiveShell(tester, const Size(1024, 768));
    expect(find.byKey(const Key('shell_navigation_rail')), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Nueva transacción'));
    await tester.pumpAndSettle();

    expect(find.text('Nueva transacción'), findsOneWidget);
    expect(find.text('Nuevo movimiento'), findsNothing);
  });

  testWidgets('las cuatro pestañas del riel cambian de rama como la barra',
      (tester) async {
    await pumpAdaptiveShell(tester, const Size(1280, 800));
    expect(find.byKey(const Key('shell_navigation_rail')), findsOneWidget);

    await tester.tap(find.text('Presupuesto'));
    await tester.pumpAndSettle();
    expect(find.text('Presupuesto mensual'), findsOneWidget);
    final budgetIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const Key('shell_tab_2')),
        matching: find.byType(Icon),
      ),
    );
    expect(budgetIcon.icon, ShellDestination.budget.selectedIcon);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);

    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    expect(find.text('Cerrar sesión'), findsOneWidget);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Usuario 👋'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cambiar entre 360 y 1024 conserva pestaña y estado de páginas',
      (tester) async {
    await pumpAdaptiveShell(tester, const Size(360, 780));
    expect(find.byType(ShellBottomBar), findsOneWidget);

    await tester.tap(find.byKey(const Key('home_toggle_amounts')));
    await tester.pumpAndSettle();
    expect(find.text('••••'), findsWidgets);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history_type_income')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_clear_filters')), findsOneWidget);

    await setViewSize(tester, const Size(1024, 768));
    expect(find.byType(ShellBottomBar), findsNothing);
    expect(find.byKey(const Key('shell_navigation_rail')), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
    expect(find.byKey(const Key('history_clear_filters')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await setViewSize(tester, const Size(360, 780));
    expect(find.byType(ShellBottomBar), findsOneWidget);
    expect(find.byKey(const Key('shell_navigation_rail')), findsNothing);
    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
    expect(find.byKey(const Key('history_clear_filters')), findsOneWidget);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('••••'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
