import 'package:agg/features/finance/domain/models/savings_goal_progress.dart';
import 'package:agg/ui/agg_money_format.dart';
import 'package:flutter/material.dart';

import '../view_models/budget_messages.dart';

/// Tarjeta de la meta de ahorro con avance de todos los tiempos (S9).
class BudgetSavingsGoalCard extends StatelessWidget {
  const BudgetSavingsGoalCard({
    super.key,
    required this.name,
    required this.progress,
    required this.saving,
    required this.onEdit,
  });

  final String? name;
  final SavingsGoalProgress? progress;
  final bool saving;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = progress;
    return Card(
      key: const Key('budget_goal_card'),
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
                    BudgetMessages.goalTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                TextButton(
                  key: const Key('budget_goal_edit'),
                  onPressed: saving ? null : onEdit,
                  child: Text(
                    current == null
                        ? BudgetMessages.configure
                        : BudgetMessages.edit,
                  ),
                ),
              ],
            ),
            if (current == null)
              Text(
                BudgetMessages.goalEmpty,
                key: const Key('budget_goal_empty'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else ...<Widget>[
              Text(
                name ?? '',
                key: const Key('budget_goal_name'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                BudgetMessages.goalAmounts(
                  formatCents(current.saved.cents),
                  formatCents(current.target.cents),
                ),
                key: const Key('budget_goal_amounts'),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  key: const Key('budget_goal_progress'),
                  value: current.ratio,
                  minHeight: 8,
                  color: scheme.primary,
                  backgroundColor: scheme.surfaceContainer,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  if (current.isComplete) ...<Widget>[
                    Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      BudgetMessages.goalComplete,
                      key: const Key('budget_goal_complete'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    BudgetMessages.percent(current.percent),
                    key: const Key('budget_goal_percent'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
