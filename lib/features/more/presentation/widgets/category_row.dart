import 'package:flutter/material.dart';

import '../../../categories/domain/entities/category.dart';
import '../../../home/presentation/widgets/category_badge.dart';
import '../values/more_messages.dart';

/// Fila de categoría con insignia, nombre y eliminación sólo si es propia (S11).
class CategoryRow extends StatelessWidget {
  const CategoryRow({
    super.key,
    required this.category,
    required this.onDelete,
  });

  final Category category;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      key: Key('category_row_${category.id}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          HomeCategoryBadge(category: category),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          if (category.isDefault)
            Text(
              MoreMessages.categoryDefault,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            IconButton(
              key: Key('category_delete_${category.id}'),
              tooltip: '${MoreMessages.delete} ${category.name}',
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: scheme.error,
              ),
            ),
        ],
      ),
    );
  }
}
