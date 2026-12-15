import 'package:flutter/material.dart';

import '../../../../ui/agg_money_format.dart';
import '../../../../ui/agg_theme.dart';
import '../values/more_messages.dart';

/// Tarjeta de ingresos o gastos con variación vs. el mes anterior (S11).
class SummaryTotalCard extends StatelessWidget {
  const SummaryTotalCard({
    super.key,
    required this.label,
    required this.cents,
    required this.amountColor,
    required this.changePercent,
    required this.increaseIsGood,
    required this.changeKey,
    required this.cardKey,
  });

  final String label;
  final int cents;
  final Color amountColor;
  final int? changePercent;
  final bool increaseIsGood;
  final Key changeKey;
  final Key cardKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AggTheme.colorsOf(context);
    final change = changePercent;
    final String changeText;
    Color changeColor;
    if (change == null) {
      changeText = MoreMessages.noComparison;
      changeColor = scheme.onSurfaceVariant;
    } else {
      final isIncrease = change >= 0;
      changeText = isIncrease
          ? MoreMessages.changeUp(change.abs())
          : MoreMessages.changeDown(change.abs());
      final good = isIncrease == increaseIsGood;
      changeColor = change == 0
          ? scheme.onSurfaceVariant
          : good
              ? colors.income
              : colors.expense;
    }

    return Card(
      key: cardKey,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatCents(cents),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              changeText,
              key: changeKey,
              style: theme.textTheme.labelMedium?.copyWith(
                color: changeColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
