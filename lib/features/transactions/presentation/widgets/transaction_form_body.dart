import 'package:flutter/material.dart';

import '../view_models/transaction_form_view_model.dart';
import 'transaction_account_selector.dart';
import 'transaction_category_section.dart';
import 'transaction_date_field.dart';
import 'transaction_type_pills.dart';

/// Cuerpo con los campos del formulario de transacción (S7, S14, S15).
class TransactionFormBody extends StatelessWidget {
  const TransactionFormBody({
    super.key,
    required this.viewModel,
    required this.onNewCategory,
    required this.onNewAccount,
    required this.onPickDate,
    required this.onSave,
  });

  final TransactionFormViewModel viewModel;
  final VoidCallback onNewCategory;
  final VoidCallback onNewAccount;
  final VoidCallback onPickDate;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = !viewModel.isBusy;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TransactionTypePills(
            selected: viewModel.type,
            enabled: enabled,
            onSelected: viewModel.setType,
          ),
          const SizedBox(height: 12),
          const _FieldLabel('Monto'),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('transaction_amount_field'),
            initialValue: viewModel.amount,
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: viewModel.setAmount,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
            decoration: const InputDecoration(
              prefixText: r'$ ',
              hintText: '0.00',
            ),
          ),
          const SizedBox(height: 12),
          TransactionCategorySection(
            viewModel: viewModel,
            onNewCategory: onNewCategory,
          ),
          const SizedBox(height: 12),
          TransactionAccountSelector(
            viewModel: viewModel,
            onNewAccount: onNewAccount,
          ),
          const SizedBox(height: 12),
          TransactionDateField(
            date: viewModel.date,
            enabled: enabled,
            onTap: onPickDate,
          ),
          const SizedBox(height: 12),
          const _FieldLabel('Descripción (opcional)'),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('transaction_description_field'),
            initialValue: viewModel.description,
            enabled: enabled,
            maxLines: 3,
            onChanged: viewModel.setDescription,
            decoration: const InputDecoration(
              hintText: 'Ej. Almuerzo con amigos…',
            ),
          ),
          if (viewModel.errorMessage != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              viewModel.errorMessage!,
              key: const Key('transaction_error_message'),
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('transaction_save_button'),
            onPressed: viewModel.isBusy ? null : onSave,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(viewModel.isSaving ? 'Guardando…' : 'Guardar'),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}
