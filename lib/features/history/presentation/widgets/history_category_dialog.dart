import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/home/presentation/widgets/category_badge.dart';
import 'package:flutter/material.dart';

import '../view_models/history_messages.dart';

/// Diálogo de categoría con todas las categorías (de ambos tipos) y la opción
/// «Todas las categorías» (S8).
class HistoryCategoryDialog extends StatelessWidget {
  const HistoryCategoryDialog({
    super.key,
    required this.categories,
    required this.onSelect,
    required this.onCancel,
  });

  final List<Category> categories;
  final ValueChanged<String?> onSelect;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(HistoryMessages.categoryFilter),
      content: SizedBox(
        width: double.maxFinite,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              TextButton(
                key: const Key('history_category_all'),
                onPressed: () => onSelect(null),
                child: const Text(
                  HistoryMessages.allCategories,
                  textAlign: TextAlign.start,
                ),
              ),
              for (final category in categories)
                TextButton(
                  key: Key('history_category_option_${category.id}'),
                  onPressed: () => onSelect(category.id),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        categoryIconData(category.iconKey),
                        size: 18,
                        color: Color(category.colour),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          category.name,
                          textAlign: TextAlign.start,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: onCancel,
          child: const Text(HistoryMessages.cancel),
        ),
      ],
    );
  }
}
