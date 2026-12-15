import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:flutter/material.dart';

import '../../../home/presentation/widgets/category_badge.dart';

/// Opción de ícono del diálogo «Nueva categoría» (S7).
class CategoryIconOption extends StatelessWidget {
  const CategoryIconOption({
    super.key,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final CategoryIcon icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Ícono ${icon.wireValue}',
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: selected ? scheme.primary : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            categoryIconData(icon),
            size: 21,
            color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
