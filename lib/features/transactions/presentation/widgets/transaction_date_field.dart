import 'package:flutter/material.dart';

import '../values/spanish_date.dart';

/// Campo de fecha que muestra solo el día calendario (S7).
class TransactionDateField extends StatelessWidget {
  const TransactionDateField({
    super.key,
    required this.date,
    required this.enabled,
    required this.onTap,
  });

  final DateTime date;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Fecha',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const Key('transaction_date_field'),
          onPressed: enabled ? onTap : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: scheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            side: BorderSide(color: scheme.outlineVariant),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.calendar_today_rounded,
                  size: 20, color: scheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  formatSpanishDate(date),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Icon(Icons.expand_more_rounded,
                  size: 20, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ],
    );
  }
}
