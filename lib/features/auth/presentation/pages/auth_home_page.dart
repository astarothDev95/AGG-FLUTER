import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../ui/agg_bottom_bar.dart';
import '../../../../ui/agg_category_style.dart';
import '../../../../ui/agg_mark.dart';
import '../../../movements/domain/entities/movement.dart';
import '../../../movements/presentation/view_models/movements_view_model.dart';
import '../../domain/entities/auth_session.dart';
import '../view_models/auth_view_model.dart';
import '../widgets/auth_messages.dart';

/// Pantalla inicial de un usuario con sesión (S1, S2).
///
/// Adopta la jerarquía de la app Android original: cabecera con la marca AGG,
/// tarjeta verde de total registrado con control de visibilidad, métricas y
/// gráfico por categoría calculados solo con los movimientos reales.
class AuthHomePage extends StatefulWidget {
  const AuthHomePage({super.key});

  @override
  State<AuthHomePage> createState() => _AuthHomePageState();
}

class _AuthHomePageState extends State<AuthHomePage> {
  bool _amountsVisible = true;

  void _toggleAmounts() {
    setState(() => _amountsVisible = !_amountsVisible);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final movementsViewModel = context.watch<MovementsViewModel>();
    final displayName = auth.session?.displayName ?? AuthSession.fallbackDisplayName;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HomeHeader(
                displayName: displayName,
                showProgress: auth.isLoading,
                onSignOut: auth.signOut,
              ),
              const SizedBox(height: 14),
              AuthMessages(viewModel: auth),
              if (auth.errorMessage != null ||
                  auth.infoMessage != null ||
                  auth.canRetry)
                const SizedBox(height: 14),
              if (movementsViewModel.isLoading)
                const SizedBox(
                  height: 280,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (movementsViewModel.errorMessage != null)
                _HomeErrorCard(
                  message: movementsViewModel.errorMessage!,
                  onRetry: movementsViewModel.load,
                )
              else
                _DashboardContent(
                  movements: movementsViewModel.movements,
                  amountsVisible: _amountsVisible,
                  onToggleAmounts: _toggleAmounts,
                  onSeeAll: () => context.go('/movimientos'),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AggBottomBar(
        selected: AggBottomDestination.home,
        onHome: () {},
        onHistory: () => context.go('/movimientos'),
        onAdd: () => context.push('/registrar'),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.displayName,
    required this.showProgress,
    required this.onSignOut,
  });

  final String displayName;
  final bool showProgress;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        const AggMark(size: 46),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'AGG',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hola, $displayName 👋',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          key: const Key('sign_out_button'),
          tooltip: 'Cerrar sesión',
          onPressed: showProgress ? null : onSignOut,
          icon: Icon(
            Icons.logout_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HomeErrorCard extends StatelessWidget {
  const _HomeErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('home_retry_button'),
            onPressed: onRetry,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.movements,
    required this.amountsVisible,
    required this.onToggleAmounts,
    required this.onSeeAll,
  });

  final List<Movement> movements;
  final bool amountsVisible;
  final VoidCallback onToggleAmounts;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final total = movements.fold<double>(
      0,
      (sum, movement) => sum + movement.amount,
    );
    final categoryTotals = <String, double>{};
    for (final movement in movements) {
      final name = movement.category.trim().isEmpty
          ? 'Sin categoría'
          : movement.category.trim();
      categoryTotals.update(
        name,
        (value) => value + movement.amount,
        ifAbsent: () => movement.amount,
      );
    }
    final categories = categoryTotals.entries
        .map(
          (entry) => _CategorySpending(
            name: entry.key,
            total: entry.value,
            color: aggCategoryVisualFor(entry.key).color,
          ),
        )
        .toList()
      ..sort((a, b) {
        final byTotal = b.total.compareTo(a.total);
        return byTotal != 0 ? byTotal : a.name.compareTo(b.name);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryCard(
          total: total,
          amountsVisible: amountsVisible,
          onToggleAmounts: onToggleAmounts,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                key: const Key('home_metric_movements'),
                icon: Icons.receipt_long_rounded,
                label: 'Movimientos',
                value: '${movements.length}',
                accent: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                key: const Key('home_metric_categories'),
                icon: Icons.pie_chart_rounded,
                label: 'Categorías',
                value: '${categories.length}',
                accent: Theme.of(context).colorScheme.tertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                'Movimientos por categoría',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            TextButton(
              key: const Key('open_movements_button'),
              onPressed: onSeeAll,
              child: const Text('Ver más'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        _CategoryBreakdown(
          categories: categories,
          total: total,
          amountsVisible: amountsVisible,
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.amountsVisible,
    required this.onToggleAmounts,
  });

  final double total;
  final bool amountsVisible;
  final VoidCallback onToggleAmounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onPrimary = scheme.onPrimary;
    return Container(
      key: const Key('home_summary_card'),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total registrado',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ),
              IconButton(
                key: const Key('home_toggle_amounts'),
                tooltip: amountsVisible
                    ? 'Ocultar importes'
                    : 'Mostrar importes',
                onPressed: onToggleAmounts,
                icon: Icon(
                  amountsVisible
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  color: onPrimary,
                ),
              ),
            ],
          ),
          Text(
            _formatAmount(total, amountsVisible),
            style: theme.textTheme.displaySmall?.copyWith(
              color: onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Todos los movimientos',
            style: theme.textTheme.bodySmall?.copyWith(
              color: onPrimary.withValues(alpha: 0.86),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(icon, size: 22, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({
    required this.categories,
    required this.total,
    required this.amountsVisible,
  });

  final List<_CategorySpending> categories;
  final double total;
  final bool amountsVisible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: const Key('home_category_chart'),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: categories.isEmpty
          ? Column(
              key: const Key('home_empty_state'),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
                  child: Column(
                    children: [
                      Icon(
                        Icons.pie_chart_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Todavía no registraste movimientos.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  SizedBox(
                    width: 146,
                    height: 146,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size.square(146),
                          painter: _SpendingDonutPainter(
                            items: categories,
                            emptyColor: scheme.surfaceContainer,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatAmount(total, amountsVisible),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Total',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0;
                            i < categories.length && i < 4;
                            i++) ...[
                          _CategoryLine(
                            item: categories[i],
                            total: total,
                            amountsVisible: amountsVisible,
                          ),
                          if (i < categories.length - 1 && i < 3)
                            const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _CategoryLine extends StatelessWidget {
  const _CategoryLine({
    required this.item,
    required this.total,
    required this.amountsVisible,
  });

  final _CategorySpending item;
  final double total;
  final bool amountsVisible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = total > 0 ? (item.total / total * 100).round() : 0;
    return Row(
      children: [
        AggCategoryBadge(categoryName: item.name, size: 30),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium,
              ),
              Text(
                '$share%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          _formatAmount(item.total, amountsVisible),
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _CategorySpending {
  const _CategorySpending({
    required this.name,
    required this.total,
    required this.color,
  });

  final String name;
  final double total;
  final Color color;
}

class _SpendingDonutPainter extends CustomPainter {
  const _SpendingDonutPainter({
    required this.items,
    required this.emptyColor,
  });

  final List<_CategorySpending> items;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 16.0;
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    if (rect.isEmpty) {
      return;
    }
    final total = items.fold<double>(0, (sum, item) => sum + item.total);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    if (total <= 0) {
      canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = emptyColor);
      return;
    }
    var startAngle = -math.pi / 2;
    for (final item in items) {
      final sweep = item.total / total * math.pi * 2;
      canvas.drawArc(rect, startAngle, sweep, false, paint..color = item.color);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _SpendingDonutPainter oldDelegate) =>
      oldDelegate.items != items || oldDelegate.emptyColor != emptyColor;
}

String _formatAmount(double value, bool visible) =>
    visible ? '\$ ${value.toStringAsFixed(2)}' : '••••';
