import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../ui/adaptive/agg_breakpoints.dart';
import '../../domain/use_cases/load_monthly_summary_use_case.dart';
import '../values/more_messages.dart';
import '../view_models/monthly_summary_view_model.dart';
import '../widgets/monthly_summary_content.dart';
import '../widgets/more_error_view.dart';
import '../widgets/more_loading_view.dart';

/// Pantalla «Resumen mensual» sobre los datos remotos (S11, S16).
class MonthlySummaryPage extends StatelessWidget {
  const MonthlySummaryPage({super.key, this.refreshListenable, this.embedded = false});

  final Listenable? refreshListenable;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MonthlySummaryViewModel>(
      create: (context) => MonthlySummaryViewModel(
        loadUseCase: context.read<LoadMonthlySummaryUseCase>(),
      )..load(),
      child: _MonthlySummaryView(
        refreshListenable: refreshListenable,
        embedded: embedded,
      ),
    );
  }
}

class _MonthlySummaryView extends StatefulWidget {
  const _MonthlySummaryView({
    required this.refreshListenable,
    required this.embedded,
  });

  final Listenable? refreshListenable;
  final bool embedded;

  @override
  State<_MonthlySummaryView> createState() => _MonthlySummaryViewState();
}

class _MonthlySummaryViewState extends State<_MonthlySummaryView> {
  late MonthlySummaryViewModel _viewModel;
  bool _initialized = false;
  bool? _wasTickerEnabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _viewModel = context.read<MonthlySummaryViewModel>();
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

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MonthlySummaryViewModel>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          MoreMessages.summaryTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: switch (viewModel.status) {
          MoreStatus.loading => const MoreLoadingView(
              indicatorKey: Key('summary_loading'),
            ),
          MoreStatus.error => MoreErrorView(
              message:
                  viewModel.errorMessage ?? MoreMessages.summaryLoadError,
              onRetry: viewModel.load,
              retryKey: const Key('summary_retry_button'),
            ),
          MoreStatus.data || MoreStatus.empty => _buildContent(viewModel),
        },
      ),
    );
  }

  Widget _buildContent(MonthlySummaryViewModel viewModel) {
    final data = viewModel.data;
    if (data == null) {
      return const MoreLoadingView(indicatorKey: Key('summary_loading'));
    }
    return AggAdaptiveBuilder(
      builder: (context, size) => MonthlySummaryContent(
        data: data,
        month: viewModel.month,
        canGoNext: viewModel.canGoNext,
        isWideLayout: !widget.embedded && size == AggWindowSize.wide,
        onPrevious: () => unawaited(viewModel.showPreviousMonth()),
        onNext: () => unawaited(viewModel.showNextMonth()),
      ),
    );
  }
}
