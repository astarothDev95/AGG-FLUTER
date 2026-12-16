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
          '$label: Resumen mensual ${compact ? 'conserva una columna' : 'usa dos columnas iguales con 24 dp'}',
          (tester) async {
        await pumpAdaptiveMore(
          tester,
          size: size,
          brightness: brightness,
          location: '/mas/resumen',
        );
        expect(tester.takeException(), isNull);
        if (compact) {
          expect(find.byKey(const Key('summary_compact_layout')),
              findsOneWidget);
          expect(find.byKey(const Key('summary_wide_layout')), findsNothing);
          expect(find.byKey(const Key('summary_wide_left_column')),
              findsNothing);
          expect(find.byKey(const Key('summary_wide_right_column')),
              findsNothing);
          expect(find.text('Balance del mes'), findsOneWidget);
          expect(find.text('Gastos por categoría'), findsOneWidget);
          return;
        }
        expect(find.byKey(const Key('summary_wide_layout')), findsOneWidget);
        expect(find.byKey(const Key('summary_compact_layout')), findsNothing);
        final left = find.byKey(const Key('summary_wide_left_column'));
        final right = find.byKey(const Key('summary_wide_right_column'));
        expect(left, findsOneWidget);
        expect(right, findsOneWidget);

        final leftRect = tester.getRect(left);
        final rightRect = tester.getRect(right);
        expect(leftRect.width, closeTo(rightRect.width, 0.01));
        expect(rightRect.left - leftRect.right, closeTo(24, 0.01));
        expect(leftRect.top, closeTo(rightRect.top, 0.01));
        expect(leftRect.bottom, closeTo(rightRect.bottom, 0.01));

        expect(
          find.descendant(
            of: left,
            matching: find.byKey(const Key('summary_previous_month_button')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: left, matching: find.text('Balance del mes')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: left,
            matching: find.byKey(const Key('summary_income_card')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: left,
            matching: find.byKey(const Key('summary_expense_card')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: left,
            matching: find.byKey(const Key('summary_insight_card')),
          ),
          findsOneWidget,
        );
        expect(
          tester.widget<SingleChildScrollView>(left),
          isA<SingleChildScrollView>(),
        );
        expect(
          find.descendant(of: right, matching: find.text('Gastos por categoría')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: right, matching: find.text('Comida')),
          findsOneWidget,
        );
        expect(
          tester.widget<SingleChildScrollView>(right),
          isA<SingleChildScrollView>(),
        );
      });
    }
  }
}
