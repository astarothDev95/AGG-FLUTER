import 'package:flutter/material.dart';

import '../../../finance/domain/models/monthly_summary.dart';
import '../values/more_messages.dart';
import '../values/more_money_format.dart';

/// Tarjeta del balance del mes comparado con el anterior (S11).
class SummaryBalanceCard extends StatelessWidget {
  const SummaryBalanceCard({super.key, required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: const Key('summary_balance_card'),
      color: scheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              MoreMessages.balance,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatSignedBalanceCents(summary.balance.cents),
              key: const Key('summary_balance_amount'),
              style: theme.textTheme.displaySmall?.copyWith(
                color: scheme.onPrimary,
              ),
            ),
            if (summary.hasPreviousData) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                MoreMessages.vsPrevious(
                  formatSignedBalanceCents(summary.previousBalance.cents),
                ),
                key: const Key('summary_previous_balance'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onPrimary.withValues(alpha: 0.9),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
