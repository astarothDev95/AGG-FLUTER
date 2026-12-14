import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../ui/agg_bottom_bar.dart';
import '../../../../ui/agg_category_style.dart';
import '../../domain/entities/movement.dart';
import '../view_models/movements_view_model.dart';

/// Pantalla de consulta de movimientos con la identidad de la app original:
/// filas con insignia de categoría, agrupadas por mes y sin filtros inventados.
class MovementsPage extends StatelessWidget {
  const MovementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MovementsViewModel>();
    final location = GoRouterState.of(context).matchedLocation;
    final canGoHome = location == '/movimientos';
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Movimientos',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: _MovementsBody(viewModel: viewModel),
      bottomNavigationBar: AggBottomBar(
        selected: AggBottomDestination.history,
        showHome: canGoHome,
        showHomeLabel: false,
        onHome: () {
          if (canGoHome) {
            context.go('/');
          }
        },
        onHistory: () {
          if (canGoHome) {
            context.go('/movimientos');
          }
        },
        onAdd: () => context.push('/registrar'),
      ),
    );
  }
}

class _MovementsBody extends StatelessWidget {
  const _MovementsBody({required this.viewModel});

  final MovementsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = viewModel.errorMessage;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('movements_retry_button'),
                onPressed: viewModel.load,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.movements.isEmpty) {
      return const _EmptyMovements();
    }

    final sorted = List<Movement>.of(viewModel.movements)
      ..sort((a, b) => b.date.compareTo(a.date));
    final entries = <Widget>[];
    String? currentMonth;
    var rowIndex = 0;
    for (final movement in sorted) {
      final month = _monthLabel(movement.date);
      if (month != currentMonth) {
        currentMonth = month;
        entries.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  month,
                  key: Key(
                    'movements_month_${movement.date.year}_'
                    '${movement.date.month}',
                  ),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                const SizedBox(height: 6),
                Divider(
                  height: 1,
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        );
      }
      entries.add(_MovementRow(
        key: Key('movement_row_${rowIndex++}'),
        movement: movement,
      ));
      entries.add(
        Divider(
          height: 1,
          color: Theme.of(context)
              .colorScheme
              .outlineVariant
              .withValues(alpha: 0.4),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: entries,
    );
  }
}

class _EmptyMovements extends StatelessWidget {
  const _EmptyMovements();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 30,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 14),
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
    );
  }
}

class _MovementRow extends StatelessWidget {
  const _MovementRow({super.key, required this.movement});

  final Movement movement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            AggCategoryBadge(
              categoryName: movement.category,
              semanticLabel: movement.category,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${movement.account} · ${movement.category}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(movement.date),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                '\$ ${movement.amount.toStringAsFixed(2)}',
                textAlign: TextAlign.end,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const List<String> _monthNames = <String>[
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

const List<String> _monthAbbreviations = <String>[
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

String _monthLabel(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.year}';

String _formatDate(DateTime date) {
  final now = DateTime.now();
  final isToday =
      date.year == now.year && date.month == now.month && date.day == now.day;
  final day = '${date.day} ${_monthAbbreviations[date.month - 1]}';
  return isToday ? 'Hoy, $day' : day;
}
