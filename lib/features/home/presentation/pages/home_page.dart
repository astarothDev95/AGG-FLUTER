import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../ui/adaptive/agg_breakpoints.dart';
import '../view_models/home_view_model.dart';
import '../widgets/balance_card.dart';
import '../widgets/category_spending_card.dart';
import '../widgets/home_feedback.dart';
import '../widgets/home_header.dart';
import '../widgets/home_wide_layout.dart';
import '../widgets/month_metrics_row.dart';
import '../widgets/month_summary_card.dart';

/// Pantalla de inicio: observa el [HomeViewModel] por Provider y cubre los
/// estados de carga, datos, vacío y error con reintento (S6, S16).
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.greetingName,
    required this.onProfileTap,
    required this.onSeeAll,
  });

  final String greetingName;
  final VoidCallback onProfileTap;
  final VoidCallback onSeeAll;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<HomeViewModel>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AggAdaptiveBuilder(
          builder: (context, size) {
            if (size == AggWindowSize.wide) {
              return HomeWideLayout(
                viewModel: viewModel,
                greetingName: widget.greetingName,
                onProfileTap: widget.onProfileTap,
                onSeeAll: widget.onSeeAll,
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HomeHeader(
                    greetingName: widget.greetingName,
                    onProfileTap: widget.onProfileTap,
                  ),
                  const SizedBox(height: 14),
                  _HomeBody(viewModel: viewModel, onSeeAll: widget.onSeeAll),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.viewModel, required this.onSeeAll});

  final HomeViewModel viewModel;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const HomeLoading();
    }
    if (viewModel.status == HomeStatus.error) {
      return HomeErrorCard(
        message: viewModel.errorMessage ?? HomeViewModel.defaultErrorMessage,
        onRetry: viewModel.load,
      );
    }

    final dashboard = viewModel.dashboard;
    if (dashboard == null) {
      return const HomeLoading();
    }
    final snapshot = dashboard.snapshot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BalanceCard(
          balanceCents: snapshot.balance.cents,
          amountsVisible: viewModel.amountsVisible,
          onToggleAmounts: viewModel.toggleAmountsVisibility,
        ),
        const SizedBox(height: 12),
        MonthMetricsRow(
          incomeCents: snapshot.monthIncome.cents,
          expenseCents: snapshot.monthExpense.cents,
          amountsVisible: viewModel.amountsVisible,
        ),
        const SizedBox(height: 14),
        CategorySpendingCard(
          snapshot: snapshot,
          categories: dashboard.categories,
          amountsVisible: viewModel.amountsVisible,
          onSeeAll: onSeeAll,
        ),
        const SizedBox(height: 14),
        MonthSummaryCard(comparison: dashboard.comparison),
      ],
    );
  }
}
