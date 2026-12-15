import 'package:flutter/material.dart';

import '../value/spanish_month.dart';

/// Encabezado de un mes del historial («diciembre 2026») (S8).
class HistoryMonthHeader extends StatelessWidget {
  const HistoryMonthHeader({super.key, required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            formatSpanishMonthYear(month),
            key: Key('history_month_${month.year}_${month.month}'),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}
