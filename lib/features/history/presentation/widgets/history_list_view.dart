import 'package:agg/features/accounts/domain/entities/account.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:flutter/material.dart';

import '../../domain/models/history_month_group.dart';
import 'history_month_header.dart';
import 'history_transaction_row.dart';

/// Lista del historial agrupada por mes calendario descendente (S8).
class HistoryListView extends StatelessWidget {
  const HistoryListView({
    super.key,
    required this.months,
    required this.categoryFor,
    required this.accountFor,
    required this.onEdit,
    required this.onDelete,
    this.today,
  });

  final List<HistoryMonthGroup> months;
  final Category? Function(String id) categoryFor;
  final Account? Function(String id) accountFor;
  final ValueChanged<String> onEdit;
  final ValueChanged<String> onDelete;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final group in months) {
      children.add(HistoryMonthHeader(month: group.month));
      for (final movement in group.movements) {
        final account = accountFor(movement.accountId);
        children.add(
          HistoryTransactionRow(
            movement: movement,
            category: categoryFor(movement.categoryId),
            accountName: account?.name ?? '',
            today: today,
            onTap: () => onEdit(movement.id),
            onEdit: () => onEdit(movement.id),
            onDelete: () => onDelete(movement.id),
          ),
        );
        children.add(
          Divider(
            height: 1,
            color: Theme.of(context)
                .colorScheme
                .outlineVariant
                .withValues(alpha: 0.4),
          ),
        );
      }
    }
    return ListView(
      key: const Key('history_list'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: children,
    );
  }
}
