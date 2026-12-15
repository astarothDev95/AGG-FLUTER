import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:flutter/material.dart';

/// Píldoras «Todos» / «Ingresos» / «Egresos» del historial (S8).
class HistoryTypePills extends StatelessWidget {
  const HistoryTypePills({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final CategoryType? selected;
  final ValueChanged<CategoryType?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _HistoryTypePill(
            key: const Key('history_type_all'),
            label: 'Todos',
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _HistoryTypePill(
            key: const Key('history_type_income'),
            label: 'Ingresos',
            selected: selected == CategoryType.income,
            onTap: () => onSelected(CategoryType.income),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _HistoryTypePill(
            key: const Key('history_type_expense'),
            label: 'Egresos',
            selected: selected == CategoryType.expense,
            onTap: () => onSelected(CategoryType.expense),
          ),
        ),
      ],
    );
  }
}

class _HistoryTypePill extends StatelessWidget {
  const _HistoryTypePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground =
        selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
