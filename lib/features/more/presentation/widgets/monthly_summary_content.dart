import 'package:flutter/material.dart';

import '../../../../ui/agg_theme.dart';
import '../../domain/models/monthly_summary_page_data.dart';
import '../values/more_messages.dart';
import 'month_selector.dart';
import 'monthly_summary_wide_content.dart';
import 'summary_balance_card.dart';
import 'summary_category_share_row.dart';
import 'summary_insight_card.dart';
import 'summary_total_card.dart';

/// Contenido del resumen mensual con selector de mes siempre disponible (S11).
class MonthlySummaryContent extends StatelessWidget {
  const MonthlySummaryContent({
    super.key,
    required this.data,
    required this.month,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    this.isWideLayout = false,
  });

  final MonthlySummaryPageData data;
  final DateTime month;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool isWideLayout;

  @override
  Widget build(BuildContext context) {
    if (isWideLayout) {
      return MonthlySummaryWideContent(
        data: data,
        month: month,
        canGoNext: canGoNext,
        onPrevious: onPrevious,
        onNext: onNext,
      );
    }
    return Column(
      key: const Key('summary_compact_layout'),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: MonthSelector(
            month: month,
            canGoNext: canGoNext,
            onPrevious: onPrevious,
            onNext: onNext,
          ),
        ),
        Expanded(
          child: data.isEmptyMonth
              ? _EmptyMonth(theme: Theme.of(context))
              : _SummaryBody(data: data),
        ),
      ],
    );
  }
}

class _EmptyMonth extends StatelessWidget {
  const _EmptyMonth({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          MoreMessages.noMovements,
          key: const Key('summary_empty'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _SummaryBody extends StatelessWidget {
  const _SummaryBody({required this.data});

  final MonthlySummaryPageData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AggTheme.colorsOf(context);
    final summary = data.summary;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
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
          const SizedBox(height: 16),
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
      ),
    );
  }
}
