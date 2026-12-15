import 'package:flutter/material.dart';

import '../view_models/transaction_form_view_model.dart';

/// Diálogo de alta de cuenta con nombre (S14).
class NewAccountDialog extends StatefulWidget {
  const NewAccountDialog({super.key, required this.viewModel});

  final TransactionFormViewModel viewModel;

  @override
  State<NewAccountDialog> createState() => _NewAccountDialogState();
}

class _NewAccountDialogState extends State<NewAccountDialog> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final created =
        await widget.viewModel.createAccount(name: _nameController.text);
    if (created && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final viewModel = widget.viewModel;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final busy = viewModel.isCreatingAccount;
        return AlertDialog(
          key: const Key('new_account_dialog'),
          title: Text(
            'Nueva cuenta',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Nombre de la cuenta',
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 6),
              TextField(
                key: const Key('new_account_name_field'),
                controller: _nameController,
                enabled: !busy,
                onChanged: (_) => viewModel.clearAccountDialogError(),
                decoration:
                    const InputDecoration(hintText: 'Ej. Caja de ahorro'),
              ),
              if (viewModel.accountDialogError != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  viewModel.accountDialogError!,
                  key: const Key('new_account_error'),
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.error),
                ),
              ],
            ],
          ),
          actions: <Widget>[
            TextButton(
              key: const Key('new_account_cancel_button'),
              onPressed: busy ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              key: const Key('new_account_save_button'),
              onPressed: busy ? null : _save,
              child: Text(busy ? 'Guardando…' : 'Guardar'),
            ),
          ],
        );
      },
    );
  }
}
