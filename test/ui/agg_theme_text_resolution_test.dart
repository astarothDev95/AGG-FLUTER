import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const String _sample = 'Texto de prueba';

Future<Color?> _renderColor(
  WidgetTester tester,
  ThemeData theme,
  TextStyle? style,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Builder(
          builder: (context) => Text(_sample, style: style),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final richText = tester.widget<RichText>(
    find.descendant(
      of: find.byType(Text),
      matching: find.byType(RichText),
    ),
  );
  return richText.text.style?.color;
}

void main() {
  testWidgets(
      'los estilos sobrescritos se pintan con onSurface sin color explícito',
      (tester) async {
    final light = AggTheme.light();
    final dark = AggTheme.dark();
    final samples = <TextStyle?>[
      light.textTheme.displaySmall,
      light.textTheme.headlineSmall,
      light.textTheme.titleMedium,
      light.textTheme.bodyLarge,
      light.textTheme.labelSmall,
    ];
    for (final style in samples) {
      expect(
        await _renderColor(tester, light, style),
        light.colorScheme.onSurface,
      );
    }

    final darkSamples = <TextStyle?>[
      dark.textTheme.displaySmall,
      dark.textTheme.headlineSmall,
      dark.textTheme.titleMedium,
      dark.textTheme.bodyLarge,
      dark.textTheme.labelSmall,
    ];
    for (final style in darkSamples) {
      expect(
        await _renderColor(tester, dark, style),
        dark.colorScheme.onSurface,
      );
    }
  });
}
