import 'package:flutter/material.dart';

import '../../../../ui/agg_money_format.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../finance/domain/models/dashboard_snapshot.dart';
import 'category_legend_row.dart';
import 'spending_donut_painter.dart';

/// «Gastos por categoría»: donut del mes, top 4 o estado vacío (S6).
class CategorySpendingCard extends StatelessWidget {
  const CategorySpendingCard({
    super.key,
    required this.snapshot,
    required this.categories,
    required this.amountsVisible,
    required this.onSeeAll,
  });

  final DashboardSnapshot snapshot;
  final Map<String, Category> categories;
  final bool amountsVisible;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = snapshot.categorySpending;
    final totalCents = items.fold<int>(
      0,
      (sum, item) => sum + item.total.cents,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Gastos por categoría',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              child: const Text('Ver más'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Card(
          key: const Key('home_category_breakdown'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: items.isEmpty
              ? _EmptyCategories(scheme: scheme, theme: theme)
              : Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 146,
                        height: 146,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                key: const Key('home_spending_donut'),
                                painter: SpendingDonutPainter(
                                  slices: snapshot.donutSlices,
                                  colors: <String, Color>{
                                    for (final entry in categories.entries)
                                      entry.key: Color(entry.value.colour),
                                  },
                                  totalCents: totalCents,
                                  emptyColor: scheme.surfaceContainer,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  formatCentsMasked(
                                    totalCents,
                                    visible: amountsVisible,
                                  ),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                Text(
                                  'Total',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: [
                            for (final share
                                in snapshot.topCategories.take(4))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: CategoryLegendRow(
                                  share: share,
                                  category: categories[share.categoryId],
                                  amountsVisible: amountsVisible,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _EmptyCategories extends StatelessWidget {
  const _EmptyCategories({required this.scheme, required this.theme});

  final ColorScheme scheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Icon(Icons.pie_chart_rounded, color: scheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            'Aún no hay gastos este mes',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
