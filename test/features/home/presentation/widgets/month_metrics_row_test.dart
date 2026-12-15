import 'package:agg/features/home/presentation/widgets/month_metrics_row.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app({required bool visible}) => MaterialApp(
      theme: AggTheme.light(),
      home: Scaffold(
        body: MonthMetricsRow(
          incomeCents: 120000,
          expenseCents: 85750,
          amountsVisible: visible,
        ),
      ),
    );

void main() {
  testWidgets('métricas planas con flechas en los colores semánticos',
      (tester) async {
    final colors = AggTheme.light().extension<AggColors>()!;
    await tester.pumpWidget(_app(visible: true));

    expect(find.text('Ingresos'), findsOneWidget);
    expect(find.text('Gastos'), findsOneWidget);
    expect(find.text(r'$1,200.00'), findsOneWidget);
    expect(find.text(r'$857.50'), findsOneWidget);
    expect(find.byType(Card), findsNothing);

    final up = tester.widget<Icon>(find.byIcon(Icons.arrow_upward_rounded));
    final down = tester.widget<Icon>(find.byIcon(Icons.arrow_downward_rounded));
    expect(up.color, colors.income);
    expect(down.color, colors.expense);

    final income = tester.widget<Text>(find.text(r'$1,200.00'));
    final expense = tester.widget<Text>(find.text(r'$857.50'));
    expect(income.style?.color, colors.income);
    expect(expense.style?.color, colors.expense);
  });

  testWidgets('importes ocultos enmascaran ambas métricas', (tester) async {
    await tester.pumpWidget(_app(visible: false));

    expect(find.text('••••'), findsNWidgets(2));
    expect(find.textContaining(r'$'), findsNothing);
  });
}
