import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/adaptive_more_helpers.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final size in adaptiveMoreSizes) {
      final compact = size.width < 600;
      final label = '${brightness.name} ${size.width.toInt()}x'
          '${size.height.toInt()}';
      testWidgets(
          '$label: Categorías ${compact ? 'conserva la columna compacta' : 'centra una columna de máximo 720 dp'}',
          (tester) async {
        await pumpAdaptiveMore(
          tester,
          size: size,
          brightness: brightness,
          location: '/mas/categorias',
        );
        expect(tester.takeException(), isNull);
        expect(find.widgetWithText(AppBar, 'Categorías'), findsOneWidget);
        expect(find.byKey(const Key('categories_pill_expense')), findsOneWidget);
        expect(find.byKey(const Key('categories_pill_income')), findsOneWidget);
        expect(find.byKey(const Key('categories_add_button')), findsOneWidget);
        expect(find.text('Comida'), findsOneWidget);
        if (compact) {
          expect(find.byKey(const Key('wide_content_width')), findsNothing);
          return;
        }
        final constrained = find.byKey(const Key('wide_content_width'));
        expect(constrained, findsOneWidget);
        final page = tester.getRect(find.byKey(const Key('shell_content')));
        final rect = tester.getRect(constrained);
        expect(rect.width, closeTo(math.min(720, page.width), 0.01));
        expect(rect.center.dx, closeTo(page.center.dx, 0.01));
        expect(find.byType(BackButton), findsOneWidget);
      });
    }
  }
}
