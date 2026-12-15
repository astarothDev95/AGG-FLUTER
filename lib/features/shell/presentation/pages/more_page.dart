import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/presentation/view_models/auth_view_model.dart';

/// Pestaña «Más»: por ahora sólo el cierre de sesión de la rúbrica (S2).
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Más',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: ListView(
        children: [
          ListTile(
            key: const Key('sign_out_button'),
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Cerrar sesión'),
            enabled: !auth.isLoading,
            onTap: auth.isLoading ? null : auth.signOut,
          ),
        ],
      ),
    );
  }
}
