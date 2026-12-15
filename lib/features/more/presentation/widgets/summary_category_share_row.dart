import 'package:flutter/material.dart';

import '../../../../ui/agg_money_format.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../finance/domain/models/category_spending.dart';
import '../../../finance/domain/values/percent_math.dart';
import '../../../home/presentation/widgets/category_badge.dart';
import '../values/more_messages.dart';

/// Fila de gasto por categoría con su parte del mes y barra de color (S11).
class SummaryCategoryShareRow extends StatelessWidget {
  const SummaryCategoryShareRow({
    super.key,
    required this.spending,
    required this.category,
    required this.monthExpenseCents,
  });

  final CategorySpending spending;
  final Category category;
  final int monthExpenseCents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = roundedSharePercent(
      spending.total.cents,
      monthExpenseCents,
    );
    final fraction = monthExpenseCents <= 0
        ? 0.0
        : (spending.total.cents / monthExpenseCents).clamp(0.0, 1.0);
    final colour = Color(category.colour);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        key: Key('summary_category_row_${category.id}'),
        children: <Widget>[
          HomeCategoryBadge(category: category),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    Text(
                      formatCents(spending.total.cents),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: LinearProgressIndicator(
                        key: Key('summary_category_bar_${category.id}'),
                        value: fraction.toDouble(),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        color: colour,
                        backgroundColor: scheme.surfaceContainer,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      MoreMessages.share(percent),
                      key: Key('summary_category_share_${category.id}'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
