import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../use_cases/load_budget_page_data_use_case.dart';
import '../use_cases/save_budget_limit_use_case.dart';
import '../use_cases/save_savings_goal_use_case.dart';
import '../view_models/budget_messages.dart';
import '../view_models/budget_view_model.dart';
import '../widgets/budget_category_section.dart';
import '../widgets/budget_general_card.dart';
import '../widgets/budget_goal_dialog.dart';
import '../widgets/budget_limit_dialog.dart';
import '../widgets/budget_savings_goal_card.dart';
import '../widgets/budget_state_views.dart';
import '../widgets/budget_tabs.dart';

/// Pestaña «Presupuesto» con límites y meta de ahorro (S9, S16).
class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key, this.refreshListenable});

  /// Señal externa compartida para recargar al guardar una transacción (S9).
  final Listenable? refreshListenable;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BudgetViewModel>(
      create: (context) => BudgetViewModel(
        loadUseCase: context.read<LoadBudgetPageDataUseCase>(),
        saveBudgetUseCase: context.read<SaveBudgetLimitUseCase>(),
        saveGoalUseCase: context.read<SaveSavingsGoalUseCase>(),
      )..load(),
      child: _BudgetView(refreshListenable: refreshListenable),
    );
  }
}

class _BudgetView extends StatefulWidget {
  const _BudgetView({required this.refreshListenable});

  final Listenable? refreshListenable;

  @override
  State<_BudgetView> createState() => _BudgetViewState();
}

class _BudgetViewState extends State<_BudgetView> {
  late BudgetViewModel _viewModel;
  bool _initialized = false;
  bool? _wasTickerEnabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _viewModel = context.read<BudgetViewModel>();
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

  Future<void> _openLimitDialog(String? categoryId) async {
    final viewModel = _viewModel;
    if (!viewModel.beginEditLimit(categoryId: categoryId)) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (_) => BudgetLimitDialog(viewModel: viewModel),
    );
    if (mounted && viewModel.isEditingLimit) {
      viewModel.dismissLimitEditor();
    }
  }

  Future<void> _openGoalDialog() async {
    final viewModel = _viewModel;
    if (!viewModel.beginEditGoal()) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (_) => BudgetGoalDialog(viewModel: viewModel),
    );
    if (mounted && viewModel.isEditingGoal) {
      viewModel.dismissGoalEditor();
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BudgetViewModel>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          BudgetMessages.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: switch (viewModel.status) {
          BudgetStatus.loading => const BudgetLoadingView(),
          BudgetStatus.error => BudgetErrorView(
              message: viewModel.errorMessage ?? BudgetMessages.loadError,
              onRetry: viewModel.load,
            ),
          BudgetStatus.data || BudgetStatus.empty => _buildContent(viewModel),
        },
      ),
    );
  }

  Widget _buildContent(BudgetViewModel viewModel) {
    final data = viewModel.data;
    if (data == null) {
      return const BudgetLoadingView();
    }
    final busy = viewModel.isBusy;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          BudgetTabs(
            onGoalTap: _openGoalDialog,
            enabled: !busy,
          ),
          const SizedBox(height: 14),
          BudgetGeneralCard(
            limit: data.generalLimit,
            progress: data.generalProgress,
            saving: viewModel.isSavingLimit,
            onEdit: () => _openLimitDialog(null),
          ),
          const SizedBox(height: 16),
          BudgetCategorySection(
            data: data,
            saving: viewModel.isSavingLimit,
            onAdd: () => _openLimitDialog(null),
            onEditCategory: (categoryId) => _openLimitDialog(categoryId),
          ),
          const SizedBox(height: 16),
          BudgetSavingsGoalCard(
            name: data.goalName,
            progress: data.goalProgress,
            saving: viewModel.isSavingGoal,
            onEdit: _openGoalDialog,
          ),
        ],
      ),
    );
  }
}
