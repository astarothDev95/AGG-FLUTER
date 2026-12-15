import 'package:flutter/material.dart';

import '../../../categories/domain/entities/category.dart';
import '../values/more_messages.dart';

/// Píldoras «Gastos» / «Ingresos» de la administración de categorías (S11).
class CategoryTypePills extends StatelessWidget {
  const CategoryTypePills({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final CategoryType selected;
  final ValueChanged<CategoryType> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _TypePill(
            key: const Key('categories_pill_expense'),
            label: MoreMessages.categoryExpenses,
            selected: selected == CategoryType.expense,
            onTap: () => onSelected(CategoryType.expense),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TypePill(
            key: const Key('categories_pill_income'),
            label: MoreMessages.categoryIncome,
            selected: selected == CategoryType.income,
            onTap: () => onSelected(CategoryType.income),
          ),
        ),
      ],
    );
  }
}

class _TypePill extends StatelessWidget {
  const _TypePill({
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
