import 'package:flutter/material.dart';

import '../view_models/budget_messages.dart';
import '../view_models/budget_view_model.dart';

/// Diálogo para configurar el límite general o el de una categoría de egreso
/// (S9). Sólo ofrece categorías de egreso y edita el borrador del ViewModel.
class BudgetLimitDialog extends StatefulWidget {
  const BudgetLimitDialog({super.key, required this.viewModel});

  final BudgetViewModel viewModel;

  @override
  State<BudgetLimitDialog> createState() => _BudgetLimitDialogState();
}

class _BudgetLimitDialogState extends State<BudgetLimitDialog> {
  static const String _generalValue = '__general__';
  late final TextEditingController _limitController;

  @override
  void initState() {
    super.initState();
    _limitController = TextEditingController(
      text: widget.viewModel.limitDraft,
    );
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    _limitController.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) {
      return;
    }
    final draft = widget.viewModel.limitDraft;
    if (_limitController.text != draft) {
      _limitController.value = TextEditingValue(
        text: draft,
        selection: TextSelection.collapsed(offset: draft.length),
      );
    }
    setState(() {});
  }

  Future<void> _save() async {
    final viewModel = widget.viewModel;
    final saved = await viewModel.saveLimit();
    if (!mounted || !saved) {
      return;
    }
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(content: Text(BudgetMessages.saved)),
    );
    Navigator.of(context).pop();
  }

  void _cancel() {
    widget.viewModel.dismissLimitEditor();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final data = viewModel.data;
    final categories = data?.expenseCategories ?? const [];
    final selected = viewModel.editingCategoryId ?? _generalValue;
    final busy = viewModel.isSavingLimit;
    return AlertDialog(
      key: const Key('budget_limit_dialog'),
      title: Text(
        BudgetMessages.editBudgetTitle,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              DropdownButtonFormField<String>(
                key: const Key('budget_category_dropdown'),
                isExpanded: true,
                initialValue: selected,
                decoration: const InputDecoration(
                  labelText: BudgetMessages.chooseCategory,
                ),
                items: <DropdownMenuItem<String>>[
                  const DropdownMenuItem<String>(
                    value: _generalValue,
                    child: Text(BudgetMessages.generalOption),
                  ),
                  for (final category in categories)
                    DropdownMenuItem<String>(
                      value: category.id,
                      child: Text(category.name),
                    ),
                ],
                onChanged: busy
                    ? null
                    : (value) => viewModel.selectBudgetCategory(
                          value == _generalValue ? null : value,
                        ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('budget_limit_input'),
                controller: _limitController,
                enabled: !busy,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: viewModel.setLimitDraft,
                decoration: const InputDecoration(
                  labelText: BudgetMessages.amountLabel,
                ),
              ),
              if (viewModel.limitError != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  viewModel.limitError!,
                  key: const Key('budget_limit_error'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: const Key('budget_cancel_button'),
          onPressed: busy ? null : _cancel,
          child: const Text(BudgetMessages.cancel),
        ),
        FilledButton(
          key: const Key('budget_save_button'),
          onPressed: busy ? null : _save,
          child: Text(busy ? 'Guardando…' : BudgetMessages.save),
        ),
      ],
    );
  }
}
