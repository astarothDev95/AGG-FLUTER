import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../accounts/domain/entities/account.dart';
import '../../../accounts/domain/repositories/account_repository.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../transactions/domain/use_cases/create_transaction_account_use_case.dart';
import '../../../transactions/domain/use_cases/create_transaction_category_use_case.dart';
import '../../../transactions/domain/use_cases/load_transaction_form_use_case.dart';
import '../../../transactions/domain/use_cases/save_transaction_use_case.dart';
import '../../../transactions/presentation/widgets/new_account_dialog.dart';
import '../values/more_messages.dart';
import '../view_models/accounts_view_model.dart';
import '../view_models/more_dialog_form_view_model.dart';
import '../widgets/account_delete_dialog.dart';
import '../widgets/accounts_content.dart';
import '../widgets/adaptive_content_width.dart';

/// Pantalla «Cuentas» de la adaptación S14 (S14, S16).
class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key, this.refreshListenable, this.embedded = false});

  final Listenable? refreshListenable;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AccountsViewModel>(
      create: (context) => AccountsViewModel(
        accounts: context.read<AccountRepository>(),
        createAccount: context.read<CreateTransactionAccountUseCase>(),
      )..load(),
      child: _AccountsView(
        refreshListenable: refreshListenable,
        embedded: embedded,
      ),
    );
  }
}

class _AccountsView extends StatefulWidget {
  const _AccountsView({required this.refreshListenable, required this.embedded});

  final Listenable? refreshListenable;
  final bool embedded;

  @override
  State<_AccountsView> createState() => _AccountsViewState();
}

class _AccountsViewState extends State<_AccountsView> {
  late AccountsViewModel _viewModel;
  bool _initialized = false;
  bool? _wasTickerEnabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _viewModel = context.read<AccountsViewModel>();
      widget.refreshListenable?.addListener(_onExternalRefresh);
    }
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled && _wasTickerEnabled == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_viewModel.refresh());
        }
      });
    }
    _wasTickerEnabled = enabled;
  }

  @override
  void dispose() {
    widget.refreshListenable?.removeListener(_onExternalRefresh);
    super.dispose();
  }

  void _onExternalRefresh() {
    if (!mounted) {
      return;
    }
    unawaited(_viewModel.refresh());
  }

  Future<void> _openNewAccountDialog() async {
    final viewModel = context.read<AccountsViewModel>();
    final createCategory = context.read<CreateTransactionCategoryUseCase>();
    final adapter = MoreDialogFormViewModel(
      loadUseCase: context.read<LoadTransactionFormUseCase>(),
      saveUseCase: context.read<SaveTransactionUseCase>(),
      createCategoryUseCase: createCategory,
      createAccountUseCase: context.read<CreateTransactionAccountUseCase>(),
      categoryType: CategoryType.expense,
      onCreateCategory: ({
        required String name,
        required CategoryType type,
        required CategoryIcon iconKey,
        required int colour,
      }) =>
          throw StateError('No se crean categorías desde Cuentas.'),
      onCreateAccount: viewModel.createAccount,
    );
    try {
      await showDialog<void>(
        context: context,
        builder: (_) => NewAccountDialog(viewModel: adapter),
      );
    } finally {
      adapter.dispose();
    }
  }

  Future<void> _confirmDelete(Account account) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AccountDeleteDialog(
        accountName: account.name,
        onCancel: () => Navigator.of(dialogContext).pop(),
        onConfirm: () {
          Navigator.of(dialogContext).pop();
          unawaited(_deleteAccount(account));
        },
      ),
    );
  }

  Future<void> _deleteAccount(Account account) async {
    final outcome = await _viewModel.deleteAccount(account.id);
    if (!mounted) {
      return;
    }
    final message = outcome.message;
    if (message == null) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: outcome.canRetry
            ? SnackBarAction(
                label: MoreMessages.retry,
                onPressed: () => unawaited(_deleteAccount(account)),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AccountsViewModel>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          MoreMessages.accountsTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: AdaptiveContentWidth(
          enabled: !widget.embedded,
          child: AccountsContent(
            viewModel: viewModel,
            onAdd: () => unawaited(_openNewAccountDialog()),
            onDelete: (account) => unawaited(_confirmDelete(account)),
          ),
        ),
      ),
    );
  }
}
