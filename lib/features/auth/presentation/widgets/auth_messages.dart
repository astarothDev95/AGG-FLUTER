import 'package:flutter/material.dart';

import '../view_models/auth_view_model.dart';

/// Mensajes de error y aviso de un flujo de autenticación, con reintento (S4).
class AuthMessages extends StatelessWidget {
  const AuthMessages({super.key, required this.viewModel});

  final AuthViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final error = viewModel.errorMessage;
    final info = viewModel.infoMessage;

    if (error == null && info == null && !viewModel.canRetry) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (error != null)
          _AuthBanner(
            message: error,
            icon: Icons.error_outline,
            background: scheme.errorContainer,
            foreground: scheme.onErrorContainer,
          ),
        if (error != null && info != null) const SizedBox(height: 8),
        if (info != null)
          _AuthBanner(
            message: info,
            icon: Icons.info_outline,
            background: scheme.primaryContainer,
            foreground: scheme.onPrimaryContainer,
          ),
        if (viewModel.canRetry)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('auth_retry_button'),
              onPressed: viewModel.isLoading ? null : viewModel.retry,
              child: const Text('Reintentar'),
            ),
          ),
      ],
    );
  }
}

class _AuthBanner extends StatelessWidget {
  const _AuthBanner({
    required this.message,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String message;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: foreground,
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: textStyle)),
        ],
      ),
    );
  }
}
