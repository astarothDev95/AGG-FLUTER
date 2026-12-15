import 'package:flutter/material.dart';

import '../view_models/budget_messages.dart';
import '../view_models/budget_view_model.dart';

/// Diálogo de la meta de ahorro: nombre y monto objetivo (S9).
class BudgetGoalDialog extends StatefulWidget {
  const BudgetGoalDialog({super.key, required this.viewModel});

  final BudgetViewModel viewModel;

  @override
  State<BudgetGoalDialog> createState() => _BudgetGoalDialogState();
}

class _BudgetGoalDialogState extends State<BudgetGoalDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;

  @override
  void initState() {
    super.initState();
    final viewModel = widget.viewModel;
    _nameController = TextEditingController(text: viewModel.goalNameDraft);
    _targetController = TextEditingController(
      text: viewModel.goalTargetDraft,
    );
    viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) {
      return;
    }
    _syncField(_nameController, widget.viewModel.goalNameDraft);
    _syncField(_targetController, widget.viewModel.goalTargetDraft);
    setState(() {});
  }

  void _syncField(TextEditingController controller, String value) {
    if (controller.text != value) {
      controller.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  Future<void> _save() async {
    final viewModel = widget.viewModel;
    final saved = await viewModel.saveGoal();
    if (!mounted || !saved) {
      return;
    }
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(content: Text(BudgetMessages.goalSaved)),
    );
    Navigator.of(context).pop();
  }

  void _cancel() {
    widget.viewModel.dismissGoalEditor();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final busy = viewModel.isSavingGoal;
    return AlertDialog(
      key: const Key('budget_goal_dialog'),
      title: Text(
        BudgetMessages.goalDialogTitle,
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
              TextField(
                key: const Key('budget_goal_name_input'),
                controller: _nameController,
                enabled: !busy,
                onChanged: viewModel.setGoalNameDraft,
                decoration: const InputDecoration(
                  labelText: BudgetMessages.goalNameLabel,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('budget_goal_target_input'),
                controller: _targetController,
                enabled: !busy,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: viewModel.setGoalTargetDraft,
                decoration: const InputDecoration(
                  labelText: BudgetMessages.goalTargetLabel,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                BudgetMessages.goalProgressCaption,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (viewModel.goalError != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  viewModel.goalError!,
                  key: const Key('budget_goal_error'),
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
          key: const Key('budget_goal_cancel_button'),
          onPressed: busy ? null : _cancel,
          child: const Text(BudgetMessages.cancel),
        ),
        FilledButton(
          key: const Key('budget_goal_save_button'),
          onPressed: busy ? null : _save,
          child: Text(busy ? 'Guardando…' : BudgetMessages.save),
        ),
      ],
    );
  }
}
