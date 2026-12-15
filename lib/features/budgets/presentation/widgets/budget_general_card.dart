import 'package:agg/features/finance/domain/models/budget_progress.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/ui/agg_money_format.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';

import '../view_models/budget_messages.dart';

/// Tarjeta del presupuesto mensual general (S9).
class BudgetGeneralCard extends StatelessWidget {
  const BudgetGeneralCard({
    super.key,
    required this.limit,
    required this.progress,
    required this.saving,
    required this.onEdit,
  });

  final Money? limit;
  final BudgetProgress progress;
  final bool saving;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AggTheme.colorsOf(context);
    final currentLimit = limit;
    return Card(
      key: const Key('budget_general_card'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    BudgetMessages.generalTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                TextButton(
                  key: const Key('budget_general_edit'),
                  onPressed: saving ? null : onEdit,
                  child: Text(
                    currentLimit == null
                        ? BudgetMessages.configure
                        : BudgetMessages.edit,
                  ),
                ),
              ],
            ),
            Text(
              currentLimit == null
                  ? BudgetMessages.noLimit
                  : formatCents(currentLimit.cents),
              key: const Key('budget_general_limit'),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _AmountColumn(
                    label: BudgetMessages.spent,
                    value: formatCents(progress.spent.cents),
                    valueColor: colors.expense,
                    alignment: CrossAxisAlignment.start,
                  ),
                ),
                Expanded(
                  child: _AmountColumn(
                    label: BudgetMessages.available,
                    value: formatCents(progress.available.cents),
                    valueColor: scheme.primary,
                    alignment: CrossAxisAlignment.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                key: const Key('budget_general_progress'),
                value: progress.ratio,
                minHeight: 8,
                color: scheme.primary,
                backgroundColor: scheme.surfaceContainer,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                BudgetMessages.percent(progress.percent),
                key: const Key('budget_general_percent'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountColumn extends StatelessWidget {
  const _AmountColumn({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.alignment,
  });

  final String label;
  final String value;
  final Color valueColor;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: alignment,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.labelLarge?.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
