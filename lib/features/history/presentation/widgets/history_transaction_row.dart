import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/home/presentation/widgets/category_badge.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/ui/agg_money_format.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';

import '../value/spanish_month.dart';
import '../view_models/history_messages.dart';

/// Fila de movimiento del historial: insignia, descripción, cuenta, fecha y
/// monto con signo y color (S8).
class HistoryTransactionRow extends StatelessWidget {
  const HistoryTransactionRow({
    super.key,
    required this.movement,
    required this.category,
    required this.accountName,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.today,
  });

  final RegisteredMovement movement;
  final Category? category;
  final String accountName;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AggTheme.colorsOf(context);
    final categoryName = category?.name ?? 'Sin categoría';
    final description = movement.description?.trim();
    final title =
        description == null || description.isEmpty ? categoryName : description;
    final isIncome = movement.type == CategoryType.income;
    final dateLabel = formatHistoryDate(movement.date, today: today);

    return InkWell(
      key: Key('history_row_${movement.id}'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: <Widget>[
              if (category != null)
                HomeCategoryBadge(category: category!, size: 42)
              else
                const SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(Icons.more_horiz_rounded),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                      ),
                    ),
                    if (accountName.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 1),
                      Text(
                        accountName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 1),
                    Text(
                      dateLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  formatSignedCents(
                    movement.amount.cents,
                    isIncome: isIncome,
                  ),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isIncome ? colors.income : colors.expense,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                key: Key('history_actions_${movement.id}'),
                tooltip: 'Opciones de transacción',
                icon: Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Text(HistoryMessages.edit),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text(HistoryMessages.delete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
