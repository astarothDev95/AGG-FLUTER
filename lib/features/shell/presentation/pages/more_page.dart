import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../auth/presentation/view_models/auth_view_model.dart';
import '../../../more/presentation/values/more_messages.dart';
import '../../../more/presentation/widgets/about_dialog.dart';
import '../../../more/presentation/widgets/more_menu_item.dart';

/// Pestaña «Más» con las entradas de la app original, Cuentas (S14) y el
/// cierre de sesión de la rúbrica (S2, S11).
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          MoreMessages.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        children: <Widget>[
          MoreMenuItem(
            key: const Key('more_summary_item'),
            icon: Icons.bar_chart_rounded,
            title: MoreMessages.summaryTitle,
            description: MoreMessages.summaryDescription,
            onTap: () => context.push('/mas/resumen'),
          ),
          MoreMenuItem(
            key: const Key('more_categories_item'),
            icon: Icons.category_rounded,
            title: MoreMessages.categoriesTitle,
            description: MoreMessages.categoriesDescription,
            onTap: () => context.push('/mas/categorias'),
          ),
          MoreMenuItem(
            key: const Key('more_accounts_item'),
            icon: Icons.account_balance_wallet_rounded,
            title: MoreMessages.accountsTitle,
            description: MoreMessages.accountsDescription,
            onTap: () => context.push('/mas/cuentas'),
          ),
          MoreMenuItem(
            key: const Key('more_about_item'),
            icon: Icons.info_rounded,
            title: MoreMessages.aboutTitle,
            description: MoreMessages.aboutDescription,
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => const MoreAboutDialog(),
            ),
          ),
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
