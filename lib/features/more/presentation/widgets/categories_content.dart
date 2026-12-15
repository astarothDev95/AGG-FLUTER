import 'package:flutter/material.dart';

import '../../../categories/domain/entities/category.dart';
import '../values/more_messages.dart';
import '../view_models/categories_view_model.dart';
import 'category_row.dart';
import 'category_type_pills.dart';
import 'more_error_view.dart';
import 'more_loading_view.dart';

/// Contenido de la pantalla de categorías según su estado (S11, S16).
class CategoriesContent extends StatelessWidget {
  const CategoriesContent({
    super.key,
    required this.viewModel,
    required this.onSelectType,
    required this.onAdd,
    required this.onDelete,
  });

  final CategoriesViewModel viewModel;
  final ValueChanged<CategoryType> onSelectType;
  final VoidCallback onAdd;
  final ValueChanged<Category> onDelete;

  @override
  Widget build(BuildContext context) {
    return switch (viewModel.status) {
      MoreStatus.loading => const MoreLoadingView(
          indicatorKey: Key('categories_loading'),
        ),
      MoreStatus.error => MoreErrorView(
          message:
              viewModel.errorMessage ?? MoreMessages.categoriesLoadError,
          onRetry: viewModel.load,
          retryKey: const Key('categories_retry_button'),
        ),
      MoreStatus.data || MoreStatus.empty => _CategoriesBody(
          viewModel: viewModel,
          onSelectType: onSelectType,
          onAdd: onAdd,
          onDelete: onDelete,
        ),
    };
  }
}

class _CategoriesBody extends StatelessWidget {
  const _CategoriesBody({
    required this.viewModel,
    required this.onSelectType,
    required this.onAdd,
    required this.onDelete,
  });

  final CategoriesViewModel viewModel;
  final ValueChanged<CategoryType> onSelectType;
  final VoidCallback onAdd;
  final ValueChanged<Category> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = viewModel.visibleCategories;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: CategoryTypePills(
            selected: viewModel.selectedType,
            onSelected: onSelectType,
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      MoreMessages.categoriesEmpty,
                      key: const Key('categories_empty'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final category = visible[index];
                    return CategoryRow(
                      category: category,
                      onDelete: () => onDelete(category),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            key: const Key('categories_add_button'),
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text(MoreMessages.categoryAdd),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ),
      ],
    );
  }
}
