import 'package:agg/features/finance/domain/models/month_expense_comparison.dart';
import 'package:agg/features/home/presentation/widgets/month_summary_card.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra el título y el mensaje exacto de comparación',
      (tester) async {
    const comparison = MonthExpenseComparison(
      kind: MonthExpenseComparisonKind.less,
      percent: 25,
      message: 'Has gastado 25% menos que el mes anterior.',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AggTheme.light(),
        home: const Scaffold(
          body: MonthSummaryCard(comparison: comparison),
        ),
      ),
    );

    expect(find.text('Resumen del mes'), findsOneWidget);
    expect(
      find.text('Has gastado 25% menos que el mes anterior.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('home_month_summary')), findsOneWidget);
  });

  testWidgets('mantiene el mensaje sin referencia anterior', (tester) async {
    const comparison = MonthExpenseComparison(
      kind: MonthExpenseComparisonKind.noReference,
      message: 'Sin gastos del mes anterior para comparar.',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AggTheme.light(),
        home: const Scaffold(
          body: MonthSummaryCard(comparison: comparison),
        ),
      ),
    );

    expect(
      find.text('Sin gastos del mes anterior para comparar.'),
      findsOneWidget,
    );
  });
}
