import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';

/// Muestra de color del diálogo «Nueva categoría» (S7).
class CategoryColorOption extends StatelessWidget {
  const CategoryColorOption({
    super.key,
    required this.label,
    required this.colour,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final Color colour;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: enabled ? onTap : null,
        customBorder: const CircleBorder(),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: colour,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(color: scheme.onSurface, width: 2)
                : null,
          ),
          child: selected
              ? Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: AggTheme.colorsOf(context).onCategorySwatch,
                )
              : null,
        ),
      ),
    );
  }
}
