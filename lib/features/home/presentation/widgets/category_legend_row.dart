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

    final badge = resolved != null
        ? HomeCategoryBadge(category: resolved)
        : Container(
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
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? (constraints.maxWidth - 30 - 7).clamp(0.0, double.infinity)
            : double.infinity;
        final maxAmountWidth = availableWidth.isFinite
            ? availableWidth * 0.55
            : double.infinity;
        return Row(
          children: [
            badge,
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxAmountWidth),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  formatCentsMasked(
                    share.total.cents,
                    visible: amountsVisible,
                  ),
                  maxLines: 1,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
