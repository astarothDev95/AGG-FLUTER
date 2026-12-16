import 'package:agg/features/shell/presentation/widgets/shell_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'adaptive_shell_helpers.dart';

const List<Size> _sizes = <Size>[
  Size(360, 780),
  Size(780, 360),
  Size(1024, 768),
  Size(1280, 800),
];

void main() {
  for (final brightness in Brightness.values) {
    for (final size in _sizes) {
      final label =
          '${brightness.name} ${size.width.toInt()}x${size.height.toInt()}';
      testWidgets('$label: sin desbordes y con la barra o el riel correctos',
          (tester) async {
        await pumpAdaptiveShell(tester, size, brightness: brightness);

        expect(tester.takeException(), isNull);
        final isCompact = size.width < 600;
        if (isCompact) {
          expect(find.byType(ShellBottomBar), findsOneWidget);
          expect(find.byKey(const Key('shell_navigation_rail')), findsNothing);
          final context = tester.element(find.byType(ShellBottomBar));
          expect(Theme.of(context).brightness, brightness);
        } else {
          expect(find.byType(ShellBottomBar), findsNothing);
          final rail = find.byKey(const Key('shell_navigation_rail'));
          expect(rail, findsOneWidget);
          final context = tester.element(rail);
          final scheme = Theme.of(context).colorScheme;
          expect(scheme.brightness, brightness);
          expect(
            tester.widget<Material>(find.byKey(const Key('shell_rail_surface')))
                .color,
            scheme.surface,
          );
        }
      });
    }
  }
}
