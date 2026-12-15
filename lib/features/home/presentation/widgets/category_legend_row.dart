import 'package:flutter/material.dart';

import '../../../categories/domain/entities/category.dart';
import '../../../finance/domain/models/category_spending.dart';
import '../../../../ui/agg_money_format.dart';
import 'category_badge.dart';

/// Fila de la leyenda del top 4: insignia, nombre, porcentaje e importe (S6).
class CategoryLegendRow extends StatelessWidget {
  const CategoryLegendRow({
    super.key,
    required this.share,
    required this.category,
    required this.amountsVisible,
  });

  final CategoryShare share;
  final Category? category;
  final bool amountsVisible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final resolved = category;

    return Row(
      children: [
        if (resolved != null)
          HomeCategoryBadge(category: resolved)
        else
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.more_horiz_rounded,
              size: 17,
              color: scheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                resolved?.name ?? share.categoryId,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              Text(
                '${share.percent}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(
          formatCentsMasked(share.total.cents, visible: amountsVisible),
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: scheme.onSurface,
          ),
        ),
      ],
    );
  }
}
