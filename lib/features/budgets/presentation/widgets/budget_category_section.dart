import 'package:flutter/material.dart';

import '../models/budget_page_data.dart';
import '../view_models/budget_messages.dart';
import 'budget_category_row.dart';

/// Sección «Por categoría» con alta y edición de límites (S9).
class BudgetCategorySection extends StatelessWidget {
  const BudgetCategorySection({
    super.key,
    required this.data,
    required this.saving,
    required this.onAdd,
    required this.onEditCategory,
  });

  final BudgetPageData data;
  final bool saving;
  final VoidCallback onAdd;
  final void Function(String categoryId) onEditCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                BudgetMessages.categories,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ),
            TextButton(
              key: const Key('budget_add_category'),
              onPressed: saving ? null : onAdd,
              child: const Text(BudgetMessages.addCategoryLimit),
            ),
          ],
        ),
        if (data.categoryBudgets.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              BudgetMessages.emptyCategories,
              key: const Key('budget_categories_empty'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (var index = 0; index < data.categoryBudgets.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            BudgetCategoryRow(
              item: data.categoryBudgets[index],
              saving: saving,
              onEdit: () => onEditCategory(
                data.categoryBudgets[index].category.id,
              ),
            ),
          ],
      ],
    );
  }
}
