import 'package:agg/features/shell/presentation/widgets/shell_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'adaptive_shell_helpers.dart';

const Key _railKey = Key('shell_navigation_rail');
const Key _railSurfaceKey = Key('shell_rail_surface');
const Key _railAddKey = Key('shell_rail_add_button');
const Key _contentKey = Key('shell_content');

void main() {
  testWidgets('a 360x780 usa la barra inferior actual y no muestra el riel',
      (tester) async {
    await pumpAdaptiveShell(tester, const Size(360, 780));

    expect(tester.takeException(), isNull);
    expect(find.byType(ShellBottomBar), findsOneWidget);
    expect(find.byKey(_railKey), findsNothing);

    final xs = adaptiveTabLabels
        .map((label) => tester.getTopLeft(find.text(label)).dx)
        .toList();
    for (var i = 1; i < xs.length; i++) {
      expect(xs[i], greaterThan(xs[i - 1]), reason: adaptiveTabLabels[i]);
    }
    expect(find.byKey(const Key('shell_tab_0')), findsOneWidget);
    expect(find.byKey(const Key('shell_tab_3')), findsOneWidget);
  });

  for (final size in const <Size>[
    Size(780, 360),
    Size(1024, 768),
    Size(1280, 800),
  ]) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';
    testWidgets('a $label usa el riel sin barra inferior ni desbordes',
        (tester) async {
      await pumpAdaptiveShell(tester, size);

      expect(tester.takeException(), isNull);
      expect(find.byKey(_railKey), findsOneWidget);
      expect(find.byType(ShellBottomBar), findsNothing);

      final rail = tester.getRect(find.byKey(_railKey));
      final content = tester.getRect(find.byKey(_contentKey));
      expect(rail.left, 0);
      expect(rail.right, lessThanOrEqualTo(content.left));

      final context = tester.element(find.byKey(_railKey));
      final scheme = Theme.of(context).colorScheme;
      expect(tester.widget<Material>(find.byKey(_railSurfaceKey)).color,
          scheme.surface);

      final ys = adaptiveTabLabels
          .map((label) => tester.getTopLeft(find.text(label)).dy)
          .toList();
      for (var i = 1; i < ys.length; i++) {
        expect(ys[i], greaterThan(ys[i - 1]), reason: adaptiveTabLabels[i]);
      }

      final destinations = ShellDestination.values;
      for (var i = 0; i < destinations.length; i++) {
        final item = find.byKey(Key('shell_tab_$i'));
        expect(item, findsOneWidget, reason: 'destino $i');
        final icon = tester.widget<Icon>(
          find.descendant(of: item, matching: find.byType(Icon)),
        );
        expect(
          icon.icon,
          i == 0
              ? destinations[i].selectedIcon
              : destinations[i].unselectedIcon,
          reason: 'icono $i',
        );
      }

      final add = find.byKey(_railAddKey);
      expect(add, findsOneWidget);
      final semantics = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Nueva transacción'), findsOneWidget);
      expect(find.text('Nueva transacción'), findsNothing);
      semantics.dispose();
      final decoration = tester
          .widget<Container>(
            find.descendant(of: add, matching: find.byType(Container)).first,
          )
          .decoration! as BoxDecoration;
      expect(decoration.color, scheme.primary);
      expect(decoration.shape, BoxShape.circle);
    });
  }
}
