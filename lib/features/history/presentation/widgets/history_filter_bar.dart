import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:flutter/material.dart';

import '../value/spanish_month.dart';
import '../view_models/history_messages.dart';
import 'history_type_pills.dart';

/// Píldoras de tipo, filtros de fecha/categoría y «Limpiar filtros» (S8).
class HistoryFilterBar extends StatelessWidget {
  const HistoryFilterBar({
    super.key,
    required this.type,
    required this.categoryName,
    required this.from,
    required this.to,
    required this.hasFilters,
    required this.onType,
    required this.onDateFilter,
    required this.onCategoryFilter,
    required this.onClearFilters,
  });

  final CategoryType? type;
  final String? categoryName;
  final DateTime? from;
  final DateTime? to;
  final bool hasFilters;
  final ValueChanged<CategoryType?> onType;
  final VoidCallback onDateFilter;
  final VoidCallback onCategoryFilter;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final hasDate = from != null && to != null;
    final dateLabel = hasDate
        ? '${formatShortDayMonth(from!)} — ${formatShortDayMonth(to!)}'
        : HistoryMessages.dateFilter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: HistoryTypePills(selected: type, onSelected: onType),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _FilterChip(
                  key: const Key('history_date_filter'),
                  icon: Icons.calendar_today_rounded,
                  label: dateLabel,
                  selected: hasDate,
                  onTap: onDateFilter,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _FilterChip(
                  key: const Key('history_category_filter'),
                  icon: Icons.local_offer_rounded,
                  label: categoryName ?? HistoryMessages.categoryFilter,
                  selected: categoryName != null,
                  onTap: onCategoryFilter,
                ),
              ),
            ],
          ),
        ),
        if (hasFilters)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                key: const Key('history_clear_filters'),
                onPressed: onClearFilters,
                child: const Text(HistoryMessages.clearFilters),
              ),
            ),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground =
        selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
