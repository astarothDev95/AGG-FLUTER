import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:flutter/material.dart';

/// Píldoras «Gasto» (por defecto) e «Ingreso» (S7).
class TransactionTypePills extends StatelessWidget {
  const TransactionTypePills({
    super.key,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final CategoryType selected;
  final bool enabled;
  final ValueChanged<CategoryType> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _TypePill(
            key: const Key('transaction_type_expense'),
            label: 'Gasto',
            icon: Icons.arrow_downward_rounded,
            selected: selected == CategoryType.expense,
            enabled: enabled,
            onTap: () => onSelected(CategoryType.expense),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TypePill(
            key: const Key('transaction_type_income'),
            label: 'Ingreso',
            icon: Icons.arrow_upward_rounded,
            selected: selected == CategoryType.income,
            enabled: enabled,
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
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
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
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
