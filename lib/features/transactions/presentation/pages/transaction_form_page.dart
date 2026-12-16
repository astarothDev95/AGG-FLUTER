import 'package:agg/ui/adaptive/agg_breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/models/saved_transaction.dart';
import '../../domain/use_cases/create_transaction_account_use_case.dart';
import '../../domain/use_cases/create_transaction_category_use_case.dart';
import '../../domain/use_cases/load_transaction_form_use_case.dart';
import '../../domain/use_cases/save_transaction_use_case.dart';
import '../view_models/transaction_form_messages.dart';
import '../view_models/transaction_form_view_model.dart';
import '../widgets/new_account_dialog.dart';
import '../widgets/new_category_dialog.dart';
import '../widgets/transaction_form_body.dart';

/// Pantalla de alta y edición de transacciones contra el servicio remoto
/// (S7, S14, S16).
class TransactionFormPage extends StatelessWidget {
  const TransactionFormPage({super.key, this.movementId, this.onSaved});

  /// Id del movimiento en edición; nulo o vacío para alta.
  final String? movementId;

  /// Aviso con la transacción guardada (y el movimiento anterior si fue
  /// edición) después de guardar con éxito.
  final ValueChanged<SavedTransaction>? onSaved;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TransactionFormViewModel>(
      create: (context) => TransactionFormViewModel(
        loadUseCase: context.read<LoadTransactionFormUseCase>(),
        saveUseCase: context.read<SaveTransactionUseCase>(),
        createCategoryUseCase: context.read<CreateTransactionCategoryUseCase>(),
        createAccountUseCase: context.read<CreateTransactionAccountUseCase>(),
        movementId: movementId,
      )..load(),
      child: _TransactionFormView(onSaved: onSaved),
    );
  }
}

class _TransactionFormView extends StatefulWidget {
  const _TransactionFormView({required this.onSaved});

  final ValueChanged<SavedTransaction>? onSaved;

  @override
  State<_TransactionFormView> createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<_TransactionFormView> {
  Future<void> _openNewCategory() async {
    final viewModel = context.read<TransactionFormViewModel>();
    await showDialog<void>(
      context: context,
      builder: (_) => NewCategoryDialog(viewModel: viewModel),
    );
  }

  Future<void> _openNewAccount() async {
    final viewModel = context.read<TransactionFormViewModel>();
    await showDialog<void>(
      context: context,
      builder: (_) => NewAccountDialog(viewModel: viewModel),
    );
  }

  Future<void> _pickDate() async {
    final viewModel = context.read<TransactionFormViewModel>();
    final picked = await showDatePicker(
      context: context,
      initialDate: viewModel.date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      viewModel.setDate(picked);
    }
  }

  Future<void> _save() async {
    final viewModel = context.read<TransactionFormViewModel>();
    final saved = await viewModel.save();
    if (!mounted || !saved) {
      return;
    }
    final savedTransaction = viewModel.lastSaved;
    if (savedTransaction != null) {
      widget.onSaved?.call(savedTransaction);
    }
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TransactionFormViewModel>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          viewModel.isEditing ? 'Editar transacción' : 'Nueva transacción',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: switch (viewModel.status) {
          TransactionFormStatus.loading => const Center(
              child: CircularProgressIndicator(
                key: Key('transaction_loading'),
              ),
            ),
          TransactionFormStatus.error => _TransactionFormError(
              message: viewModel.loadErrorMessage ??
                  TransactionFormMessages.loadFailure,
              onRetry: viewModel.load,
            ),
          TransactionFormStatus.data => AggAdaptiveBuilder(
              builder: (context, size) {
                final body = TransactionFormBody(
                  viewModel: viewModel,
                  onNewCategory: _openNewCategory,
                  onNewAccount: _openNewAccount,
                  onPickDate: _pickDate,
                  onSave: _save,
                );
                if (size == AggWindowSize.compact) {
                  return body;
                }
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    key: const Key('transaction_form_wide_column'),
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: SizedBox(width: double.infinity, child: body),
                  ),
                );
              },
            ),
        },
      ),
    );
  }
}

class _TransactionFormError extends StatelessWidget {
  const _TransactionFormError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('transaction_retry_button'),
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
