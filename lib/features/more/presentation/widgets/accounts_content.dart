import 'package:flutter/material.dart';

import '../../../accounts/domain/entities/account.dart';
import '../values/more_messages.dart';
import '../view_models/accounts_view_model.dart';
import 'more_error_view.dart';
import 'more_loading_view.dart';

/// Contenido de la pantalla de cuentas según su estado (S14, S16).
class AccountsContent extends StatelessWidget {
  const AccountsContent({
    super.key,
    required this.viewModel,
    required this.onAdd,
    required this.onDelete,
  });

  final AccountsViewModel viewModel;
  final VoidCallback onAdd;
  final ValueChanged<Account> onDelete;

  @override
  Widget build(BuildContext context) {
    return switch (viewModel.status) {
      MoreStatus.loading => const MoreLoadingView(
          indicatorKey: Key('accounts_loading'),
        ),
      MoreStatus.error => MoreErrorView(
          message: viewModel.errorMessage ?? MoreMessages.accountsLoadError,
          onRetry: viewModel.load,
          retryKey: const Key('accounts_retry_button'),
        ),
      MoreStatus.data || MoreStatus.empty => _AccountsBody(
          viewModel: viewModel,
          onAdd: onAdd,
          onDelete: onDelete,
        ),
    };
  }
}

class _AccountsBody extends StatelessWidget {
  const _AccountsBody({
    required this.viewModel,
    required this.onAdd,
    required this.onDelete,
  });

  final AccountsViewModel viewModel;
  final VoidCallback onAdd;
  final ValueChanged<Account> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accounts = viewModel.accounts;
    return Column(
      children: <Widget>[
        Expanded(
          child: accounts.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      MoreMessages.accountsEmpty,
                      key: const Key('accounts_empty'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  itemCount: accounts.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final account = accounts[index];
                    return Padding(
                      key: Key('account_row_${account.id}'),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.account_balance_wallet_rounded,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              account.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                          IconButton(
                            key: Key('account_delete_${account.id}'),
                            tooltip: '${MoreMessages.delete} ${account.name}',
                            onPressed: () => onDelete(account),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: scheme.error,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            key: const Key('accounts_add_button'),
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text(MoreMessages.accountAdd),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ),
      ],
    );
  }
}
