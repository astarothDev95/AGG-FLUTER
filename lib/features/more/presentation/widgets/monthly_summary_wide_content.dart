import 'package:flutter/material.dart';

import '../../../../ui/agg_theme.dart';
import '../../domain/models/monthly_summary_page_data.dart';
import '../values/more_messages.dart';
import 'month_selector.dart';
import 'summary_balance_card.dart';
import 'summary_category_share_row.dart';
import 'summary_insight_card.dart';
import 'summary_total_card.dart';

/// Dos columnas iguales de 24 dp de separación para ventanas anchas (S18).
class MonthlySummaryWideContent extends StatelessWidget {
  const MonthlySummaryWideContent({
    super.key,
    required this.data,
    required this.month,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
  });

  final MonthlySummaryPageData data;
  final DateTime month;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        key: const Key('summary_wide_layout'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              key: const Key('summary_wide_left_column'),
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  MonthSelector(
                    month: month,
                    canGoNext: canGoNext,
                    onPrevious: onPrevious,
                    onNext: onNext,
                  ),
                  const SizedBox(height: 12),
                  if (data.isEmptyMonth)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        MoreMessages.noMovements,
                        key: const Key('summary_empty'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    ..._totalsSection(context),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: SingleChildScrollView(
              key: const Key('summary_wide_right_column'),
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              child: _WideCategoryBreakdown(data: data),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _totalsSection(BuildContext context) {
    final summary = data.summary;
    final colors = AggTheme.colorsOf(context);
    return <Widget>[
      SummaryBalanceCard(summary: summary),
      const SizedBox(height: 12),
      Row(
        children: <Widget>[
          Expanded(
            child: SummaryTotalCard(
              cardKey: const Key('summary_income_card'),
              label: MoreMessages.income,
              cents: summary.income.cents,
              amountColor: colors.income,
              changePercent: summary.incomeChangePercent,
              increaseIsGood: true,
              changeKey: const Key('summary_income_change'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SummaryTotalCard(
              cardKey: const Key('summary_expense_card'),
              label: MoreMessages.expenses,
              cents: summary.expense.cents,
              amountColor: colors.expense,
              changePercent: summary.expenseChangePercent,
              increaseIsGood: false,
              changeKey: const Key('summary_expense_change'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      SummaryInsightCard(comparison: data.comparison),
    ];
  }
}

class _WideCategoryBreakdown extends StatelessWidget {
  const _WideCategoryBreakdown({required this.data});

  final MonthlySummaryPageData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = data.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          MoreMessages.byCategory,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        if (summary.expensesByCategory.isEmpty)
          Text(
            MoreMessages.noExpenses,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          for (final spending in summary.expensesByCategory)
            if (data.categories[spending.categoryId] case final category?)
              SummaryCategoryShareRow(
                spending: spending,
                category: category,
                monthExpenseCents: summary.expense.cents,
              ),
      ],
    );
  }
}
