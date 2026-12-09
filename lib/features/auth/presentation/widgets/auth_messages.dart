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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (error != null)
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (info != null) Text(info),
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
