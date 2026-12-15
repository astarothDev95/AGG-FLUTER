import 'package:flutter/material.dart';

import '../view_models/transaction_form_view_model.dart';

/// Selector de cuenta remota con opción «Nueva cuenta» (S14).
class TransactionAccountSelector extends StatelessWidget {
  const TransactionAccountSelector({
    super.key,
    required this.viewModel,
    required this.onNewAccount,
  });

  final TransactionFormViewModel viewModel;
  final VoidCallback onNewAccount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedId =
        viewModel.accounts.any((account) => account.id == viewModel.accountId)
            ? viewModel.accountId
            : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Cuenta',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonHideUnderline(
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButton<String>(
              key: const Key('transaction_account_dropdown'),
              value: selectedId,
              isExpanded: true,
              hint: Text(
                'Seleccioná una cuenta',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              items: viewModel.accounts
                  .map(
                    (account) => DropdownMenuItem<String>(
                      value: account.id,
                      child: Text(
                        account.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(growable: false),
              onChanged: viewModel.isBusy
                  ? null
                  : (value) => viewModel.setAccount(value),
            ),
          ),
        ),
        if (viewModel.accounts.isEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            'Aún no tenés cuentas. Creá una nueva para guardar tu movimiento.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const Key('transaction_new_account_button'),
            onPressed: viewModel.isBusy ? null : onNewAccount,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Nueva cuenta'),
          ),
        ),
      ],
    );
  }
}
