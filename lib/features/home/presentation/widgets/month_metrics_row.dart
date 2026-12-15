import 'package:flutter/material.dart';

import '../../../../ui/agg_money_format.dart';
import '../../../../ui/agg_theme.dart';

/// Métricas planas del mes: ingresos y gastos, sin tarjetas (S6).
class MonthMetricsRow extends StatelessWidget {
  const MonthMetricsRow({
    super.key,
    required this.incomeCents,
    required this.expenseCents,
    required this.amountsVisible,
  });

  final int incomeCents;
  final int expenseCents;
  final bool amountsVisible;

  @override
  Widget build(BuildContext context) {
    final colors = AggTheme.colorsOf(context);
    return Row(
      children: [
        Expanded(
          child: _Metric(
            label: 'Ingresos',
            cents: incomeCents,
            color: colors.income,
            icon: Icons.arrow_upward_rounded,
            amountsVisible: amountsVisible,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Metric(
            label: 'Gastos',
            cents: expenseCents,
            color: colors.expense,
            icon: Icons.arrow_downward_rounded,
            amountsVisible: amountsVisible,
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.cents,
    required this.color,
    required this.icon,
    required this.amountsVisible,
  });

  final String label;
  final int cents;
  final Color color;
  final IconData icon;
  final bool amountsVisible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                formatCentsMasked(cents, visible: amountsVisible),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
