import 'package:flutter/material.dart';

import '../view_models/budget_messages.dart';

/// Píldoras «Presupuesto» (estática) y «Meta de ahorro» (S9).
class BudgetTabs extends StatelessWidget {
  const BudgetTabs({
    super.key,
    required this.onGoalTap,
    required this.enabled,
  });

  final VoidCallback onGoalTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _BudgetPill(
            key: const Key('budget_tab_budget'),
            label: BudgetMessages.budgetTab,
            selected: true,
            enabled: false,
            onTap: null,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _BudgetPill(
            key: const Key('budget_tab_goal'),
            label: BudgetMessages.goalTab,
            selected: false,
            enabled: enabled,
            onTap: onGoalTap,
          ),
        ),
      ],
    );
  }
}

class _BudgetPill extends StatelessWidget {
  const _BudgetPill({
    super.key,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground =
        selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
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
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: enabled || selected
                    ? foreground
                    : scheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
