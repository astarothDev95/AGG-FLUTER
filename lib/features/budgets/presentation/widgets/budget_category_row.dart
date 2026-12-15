import 'package:agg/features/home/presentation/widgets/category_badge.dart';
import 'package:agg/ui/agg_money_format.dart';
import 'package:flutter/material.dart';

import '../models/budget_page_data.dart';
import '../view_models/budget_messages.dart';

/// Fila de límite por categoría de egreso con barra en su color (S9).
class BudgetCategoryRow extends StatelessWidget {
  const BudgetCategoryRow({
    super.key,
    required this.item,
    required this.saving,
    required this.onEdit,
  });

  final BudgetCategoryProgress item;
  final bool saving;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final category = item.category;
    final color = Color(category.colour);
    final progress = item.progress;
    return Card(
      key: Key('budget_category_row_${category.id}'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            HomeCategoryBadge(category: category, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    category.name,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    BudgetMessages.categoryAmounts(
                      formatCents(progress.spent.cents),
                      formatCents(item.limit.cents),
                    ),
                    key: Key('budget_category_amounts_${category.id}'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      key: Key('budget_category_progress_${category.id}'),
                      value: progress.ratio,
                      minHeight: 6,
                      color: color,
                      backgroundColor: scheme.surfaceContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  BudgetMessages.percent(progress.percent),
                  key: Key('budget_category_percent_${category.id}'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                TextButton(
                  key: Key('budget_category_edit_${category.id}'),
                  onPressed: saving ? null : onEdit,
                  child: const Text(BudgetMessages.edit),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
