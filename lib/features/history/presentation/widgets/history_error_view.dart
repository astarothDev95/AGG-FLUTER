import 'package:flutter/material.dart';

import '../view_models/history_messages.dart';

/// Estado de error del historial con «Reintentar» (S16).
class HistoryErrorView extends StatelessWidget {
  const HistoryErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('history_retry_button'),
              onPressed: onRetry,
              child: const Text(HistoryMessages.retry),
            ),
          ],
        ),
      ),
    );
  }
}
