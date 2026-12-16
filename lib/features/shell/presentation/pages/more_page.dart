import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../auth/presentation/view_models/auth_view_model.dart';
import '../../../more/presentation/pages/accounts_page.dart';
import '../../../more/presentation/pages/categories_page.dart';
import '../../../more/presentation/pages/monthly_summary_page.dart';
import '../../../more/presentation/values/more_messages.dart';
import '../../../more/presentation/widgets/about_dialog.dart';
import '../../../more/presentation/widgets/more_menu_item.dart';
import '../../../../ui/adaptive/agg_breakpoints.dart';

enum _MorePane { summary, categories, accounts }

/// Pestaña «Más» con las entradas de la app original, Cuentas (S14) y el
/// cierre de sesión de la rúbrica (S2, S11). En ventanas anchas usa el
/// list-detalle 40/60 de la app original (S18).
class MorePage extends StatefulWidget {
  const MorePage({super.key, this.refreshListenable});

  final Listenable? refreshListenable;

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  _MorePane _selected = _MorePane.summary;

  @override
  Widget build(BuildContext context) {
    return AggAdaptiveBuilder(
      builder: (context, size) => size == AggWindowSize.wide
          ? _buildWide(context)
          : _buildCompact(context),
    );
  }

  Widget _buildCompact(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: _appBar(theme),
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
            onTap: () => _showAbout(context),
          ),
          _signOutTile(auth),
        ],
      ),
    );
  }

  Widget _buildWide(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final theme = Theme.of(context);
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    return Row(
      key: const Key('more_wide_layout'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          flex: 2,
          child: Scaffold(
            key: const Key('more_menu_pane'),
            appBar: _appBar(theme),
            body: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              children: <Widget>[
                MoreMenuItem(
                  key: const Key('more_summary_item'),
                  icon: Icons.bar_chart_rounded,
                  title: MoreMessages.summaryTitle,
                  description: MoreMessages.summaryDescription,
                  selected: _selected == _MorePane.summary,
                  onTap: () => setState(() => _selected = _MorePane.summary),
                ),
                MoreMenuItem(
                  key: const Key('more_categories_item'),
                  icon: Icons.category_rounded,
                  title: MoreMessages.categoriesTitle,
                  description: MoreMessages.categoriesDescription,
                  selected: _selected == _MorePane.categories,
                  onTap: () => setState(() => _selected = _MorePane.categories),
                ),
                MoreMenuItem(
                  key: const Key('more_accounts_item'),
                  icon: Icons.account_balance_wallet_rounded,
                  title: MoreMessages.accountsTitle,
                  description: MoreMessages.accountsDescription,
                  selected: _selected == _MorePane.accounts,
                  onTap: () => setState(() => _selected = _MorePane.accounts),
                ),
                MoreMenuItem(
                  key: const Key('more_about_item'),
                  icon: Icons.info_rounded,
                  title: MoreMessages.aboutTitle,
                  description: MoreMessages.aboutDescription,
                  onTap: () => _showAbout(context),
                ),
                _signOutTile(auth),
              ],
            ),
          ),
        ),
        const VerticalDivider(
          key: Key('more_vertical_divider'),
          width: 1,
          thickness: 1,
        ),
        Expanded(
          flex: 3,
          child: KeyedSubtree(
            key: const Key('more_detail_pane'),
            child: isCurrent
                ? switch (_selected) {
                    _MorePane.summary => MonthlySummaryPage(
                        refreshListenable: widget.refreshListenable,
                        embedded: true,
                      ),
                    _MorePane.categories => CategoriesPage(
                        refreshListenable: widget.refreshListenable,
                        embedded: true,
                      ),
                    _MorePane.accounts => AccountsPage(
                        refreshListenable: widget.refreshListenable,
                        embedded: true,
                      ),
                  }
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _appBar(ThemeData theme) {
    return AppBar(
      title: Text(
        MoreMessages.title,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  Future<void> _showAbout(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const MoreAboutDialog(),
    );
  }

  Widget _signOutTile(AuthViewModel auth) {
    return ListTile(
      key: const Key('sign_out_button'),
      leading: const Icon(Icons.logout_rounded),
      title: const Text('Cerrar sesión'),
      enabled: !auth.isLoading,
      onTap: auth.isLoading ? null : auth.signOut,
    );
  }
}
