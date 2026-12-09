import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../view_models/auth_view_model.dart';
import '../widgets/auth_messages.dart';

/// Pantalla inicial de un usuario con sesión (S1, S2).
///
/// Muestra quién tiene la sesión, el acceso al flujo de movimientos de esta
/// etapa y la acción de cerrar sesión.
class AuthHomePage extends StatelessWidget {
  const AuthHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final email = viewModel.session?.email;

    return Scaffold(
      appBar: AppBar(title: const Text('Inicio')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            email == null ? 'Sesión iniciada.' : 'Sesión iniciada como $email',
          ),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('open_movements_button'),
            onPressed: viewModel.isLoading
                ? null
                : () => context.go('/movimientos'),
            child: const Text('Movimientos'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('sign_out_button'),
            onPressed: viewModel.isLoading ? null : viewModel.signOut,
            child: const Text('Cerrar sesión'),
          ),
          const SizedBox(height: 16),
          AuthMessages(viewModel: viewModel),
        ],
      ),
    );
  }
}
