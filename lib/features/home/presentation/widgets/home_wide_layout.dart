import 'package:flutter/material.dart';

import '../view_models/home_view_model.dart';
import 'balance_card.dart';
import 'category_spending_card.dart';
import 'home_feedback.dart';
import 'home_header.dart';
import 'month_metrics_row.dart';
import 'month_summary_card.dart';

/// Inicio ancho (>= 600 dp): cabecera de ancho completo y, con datos, dos
/// columnas iguales que se desplazan por separado (S18).
class HomeWideLayout extends StatelessWidget {
  const HomeWideLayout({
    super.key,
    required this.viewModel,
    required this.greetingName,
    required this.onProfileTap,
    required this.onSeeAll,
  });

  final HomeViewModel viewModel;
  final String greetingName;
  final VoidCallback onProfileTap;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHeader(
            greetingName: greetingName,
            onProfileTap: onProfileTap,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: _WideHomeBody(viewModel: viewModel, onSeeAll: onSeeAll),
          ),
        ],
      ),
    );
  }
}

class _WideHomeBody extends StatelessWidget {
  const _WideHomeBody({required this.viewModel, required this.onSeeAll});

  final HomeViewModel viewModel;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const HomeLoading();
    }
    if (viewModel.status == HomeStatus.error) {
      return Center(
        child: HomeErrorCard(
          message: viewModel.errorMessage ?? HomeViewModel.defaultErrorMessage,
          onRetry: viewModel.load,
        ),
      );
    }

    final dashboard = viewModel.dashboard;
    if (dashboard == null) {
      return const HomeLoading();
    }
    final snapshot = dashboard.snapshot;
    final amountsVisible = viewModel.amountsVisible;

    return Row(
      key: const Key('home_wide_panes'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          key: const Key('home_wide_left_pane'),
          child: SingleChildScrollView(
            key: const Key('home_wide_left_scroll'),
            primary: false,
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BalanceCard(
                  balanceCents: snapshot.balance.cents,
                  amountsVisible: amountsVisible,
                  onToggleAmounts: viewModel.toggleAmountsVisibility,
                ),
                const SizedBox(height: 12),
                MonthMetricsRow(
                  incomeCents: snapshot.monthIncome.cents,
                  expenseCents: snapshot.monthExpense.cents,
                  amountsVisible: amountsVisible,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          key: const Key('home_wide_right_pane'),
          child: SingleChildScrollView(
            key: const Key('home_wide_right_scroll'),
            primary: false,
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CategorySpendingCard(
                  snapshot: snapshot,
                  categories: dashboard.categories,
                  amountsVisible: amountsVisible,
                  onSeeAll: onSeeAll,
                ),
                const SizedBox(height: 14),
                MonthSummaryCard(comparison: dashboard.comparison),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
