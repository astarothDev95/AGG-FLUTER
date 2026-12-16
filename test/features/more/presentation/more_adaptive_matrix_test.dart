import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/adaptive_more_helpers.dart';

const List<String> _menuLabels = <String>[
  'Resumen mensual',
  'Categorías',
  'Cuentas',
  'Acerca de AGG',
  'Cerrar sesión',
];

void main() {
  for (final brightness in Brightness.values) {
    for (final size in adaptiveMoreSizes) {
      final compact = size.width < 600;
      final label = '${brightness.name} ${size.width.toInt()}x'
          '${size.height.toInt()}';
      testWidgets(
          '$label: Más ${compact ? 'conserva el menú compacto' : 'usa dos paneles 40/60'}',
          (tester) async {
        await pumpAdaptiveMore(
          tester,
          size: size,
          brightness: brightness,
          location: '/mas',
        );
        expect(tester.takeException(), isNull);
        if (compact) {
          expect(find.byKey(const Key('more_wide_layout')), findsNothing);
          expect(find.byKey(const Key('more_menu_pane')), findsNothing);
          expect(find.byKey(const Key('more_detail_pane')), findsNothing);
          expect(find.byKey(const Key('more_vertical_divider')), findsNothing);
          expect(find.widgetWithText(AppBar, 'Más'), findsOneWidget);
          for (final text in _menuLabels) {
            expect(find.text(text), findsWidgets, reason: text);
          }
          return;
        }
        expect(find.byKey(const Key('more_wide_layout')), findsOneWidget);
        final menu = find.byKey(const Key('more_menu_pane'));
        final detail = find.byKey(const Key('more_detail_pane'));
        expect(menu, findsOneWidget);
        expect(detail, findsOneWidget);
        expect(find.byKey(const Key('more_vertical_divider')), findsOneWidget);
        expect(find.widgetWithText(AppBar, 'Más'), findsOneWidget);
        expect(find.widgetWithText(AppBar, 'Resumen mensual'), findsOneWidget);

        final content = tester.getRect(find.byKey(const Key('shell_content')));
        final menuRect = tester.getRect(menu);
        final detailRect = tester.getRect(detail);
        expect(
          menuRect.width / (menuRect.width + detailRect.width),
          closeTo(0.4, 0.01),
        );
        expect(menuRect.left, closeTo(content.left, 0.01));
        expect(detailRect.right, closeTo(content.right, 0.01));
        expect(menuRect.right, lessThanOrEqualTo(detailRect.left));

        final scheme = Theme.of(tester.element(menu)).colorScheme;
        final summaryTile = tester.widget<ListTile>(
          find.descendant(
            of: find.byKey(const Key('more_summary_item')),
            matching: find.byType(ListTile),
          ),
        );
        expect(summaryTile.tileColor, scheme.primaryContainer);
        expect(currentLocation(tester), '/mas');

        for (final text in _menuLabels) {
          final finder = find.text(text);
          if (finder.evaluate().isEmpty) {
            final scrollable = find
                .descendant(of: menu, matching: find.byType(Scrollable))
                .first;
            await tester.scrollUntilVisible(finder, 80, scrollable: scrollable);
          }
          expect(finder, findsWidgets, reason: text);
        }
      });
    }
  }
}
