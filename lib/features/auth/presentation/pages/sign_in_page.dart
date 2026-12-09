import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../view_models/auth_view_model.dart';
import '../widgets/auth_messages.dart';

/// Pantalla de inicio de sesión (S1, S2).
///
/// La navegación posterior al ingreso la resuelve el guardián de rutas: al pasar
/// a sesión iniciada, el ruteo devuelve al usuario a la ruta que había pedido.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            key: const Key('sign_in_email_field'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: const InputDecoration(labelText: 'Correo electrónico'),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('sign_in_password_field'),
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Contraseña'),
          ),
          const SizedBox(height: 16),
          AuthMessages(viewModel: viewModel),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('sign_in_button'),
            onPressed: viewModel.isLoading
                ? null
                : () => viewModel.signIn(
                      email: _emailController.text,
                      password: _passwordController.text,
                    ),
            child: viewModel.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Ingresar'),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('go_to_sign_up_button'),
            onPressed:
                viewModel.isLoading ? null : () => context.go('/registro'),
            child: const Text('Crear cuenta'),
          ),
        ],
      ),
    );
  }
}
