import 'package:flutter/material.dart';

import '../values/more_messages.dart';

/// Estado de error de una pantalla de Más con «Reintentar» (S16).
class MoreErrorView extends StatelessWidget {
  const MoreErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    required this.retryKey,
  });

  final String message;
  final VoidCallback onRetry;
  final Key retryKey;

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
              key: retryKey,
              onPressed: onRetry,
              child: const Text(MoreMessages.retry),
            ),
          ],
        ),
      ),
    );
  }
}
