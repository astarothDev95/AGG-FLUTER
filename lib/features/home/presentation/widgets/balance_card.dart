import 'package:flutter/material.dart';

import '../../../../ui/agg_money_format.dart';

/// Tarjeta verde del balance acumulado con alternador de importes (S6).
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.balanceCents,
    required this.amountsVisible,
    required this.onToggleAmounts,
  });

  final int balanceCents;
  final bool amountsVisible;
  final VoidCallback onToggleAmounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      key: const Key('home_balance_card'),
      color: scheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Balance actual',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('home_toggle_amounts'),
                  tooltip: amountsVisible
                      ? 'Ocultar importes'
                      : 'Mostrar importes',
                  onPressed: onToggleAmounts,
                  icon: Icon(
                    amountsVisible
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    color: scheme.onPrimary,
                  ),
                ),
              ],
            ),
            Text(
              formatCentsMasked(balanceCents, visible: amountsVisible),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Ingresos menos gastos acumulados',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onPrimary.withValues(alpha: 0.86),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
