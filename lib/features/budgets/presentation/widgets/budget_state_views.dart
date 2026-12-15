import 'package:flutter/material.dart';

import '../view_models/budget_messages.dart';

/// Estado de carga del presupuesto (S16).
class BudgetLoadingView extends StatelessWidget {
  const BudgetLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(key: Key('budget_loading')),
    );
  }
}

/// Estado de error del presupuesto con «Reintentar» (S16).
class BudgetErrorView extends StatelessWidget {
  const BudgetErrorView({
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
              key: const Key('budget_retry_button'),
              onPressed: onRetry,
              child: const Text(BudgetMessages.retry),
            ),
          ],
        ),
      ),
    );
  }
}
