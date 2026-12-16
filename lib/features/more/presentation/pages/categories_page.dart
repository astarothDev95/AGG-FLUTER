import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/repositories/category_repository.dart';
import '../../../transactions/domain/use_cases/create_transaction_account_use_case.dart';
import '../../../transactions/domain/use_cases/create_transaction_category_use_case.dart';
import '../../../transactions/domain/use_cases/load_transaction_form_use_case.dart';
import '../../../transactions/domain/use_cases/save_transaction_use_case.dart';
import '../../../transactions/presentation/widgets/new_category_dialog.dart';
import '../values/more_messages.dart';
import '../view_models/categories_view_model.dart';
import '../view_models/more_dialog_form_view_model.dart';
import '../widgets/adaptive_content_width.dart';
import '../widgets/categories_content.dart';
import '../widgets/category_delete_dialog.dart';

/// Pantalla «Categorías» sobre los datos remotos (S11, S16).
class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key, this.refreshListenable, this.embedded = false});

  final Listenable? refreshListenable;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CategoriesViewModel>(
      create: (context) => CategoriesViewModel(
        categories: context.read<CategoryRepository>(),
        createCategory: context.read<CreateTransactionCategoryUseCase>(),
      )..load(),
      child: _CategoriesView(
        refreshListenable: refreshListenable,
        embedded: embedded,
      ),
    );
  }
}

class _CategoriesView extends StatefulWidget {
  const _CategoriesView({required this.refreshListenable, required this.embedded});

  final Listenable? refreshListenable;
  final bool embedded;

  @override
  State<_CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<_CategoriesView> {
  late CategoriesViewModel _viewModel;
  bool _initialized = false;
  bool? _wasTickerEnabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _viewModel = context.read<CategoriesViewModel>();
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

  Future<void> _openNewCategoryDialog() async {
    final viewModel = context.read<CategoriesViewModel>();
    final createAccount = context.read<CreateTransactionAccountUseCase>();
    final adapter = MoreDialogFormViewModel(
      loadUseCase: context.read<LoadTransactionFormUseCase>(),
      saveUseCase: context.read<SaveTransactionUseCase>(),
      createCategoryUseCase: context.read<CreateTransactionCategoryUseCase>(),
      createAccountUseCase: createAccount,
      categoryType: viewModel.selectedType,
      onCreateCategory: viewModel.createCategory,
      onCreateAccount: ({required String name}) => createAccount(name: name),
    );
    try {
      await showDialog<void>(
        context: context,
        builder: (_) => NewCategoryDialog(viewModel: adapter),
      );
    } finally {
      adapter.dispose();
    }
  }

  Future<void> _confirmDelete(Category category) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => CategoryDeleteDialog(
        categoryName: category.name,
        onCancel: () => Navigator.of(dialogContext).pop(),
        onConfirm: () {
          Navigator.of(dialogContext).pop();
          unawaited(_deleteCategory(category));
        },
      ),
    );
  }

  Future<void> _deleteCategory(Category category) async {
    final outcome = await _viewModel.deleteCategory(category.id);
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
                onPressed: () => unawaited(_deleteCategory(category)),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CategoriesViewModel>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          MoreMessages.categoriesTitle,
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
          child: CategoriesContent(
            viewModel: viewModel,
            onSelectType: viewModel.selectType,
            onAdd: () => unawaited(_openNewCategoryDialog()),
            onDelete: (category) => unawaited(_confirmDelete(category)),
          ),
        ),
      ),
    );
  }
}
