import 'package:flutter/material.dart';

import '../../../home/presentation/widgets/category_badge.dart';
import '../view_models/transaction_form_view_model.dart';
import 'transaction_quick_category_tile.dart';

/// Selector de categoría limitado al tipo actual, accesos rápidos por uso y
/// ficha «Nueva categoría» (S7).
class TransactionCategorySection extends StatelessWidget {
  const TransactionCategorySection({
    super.key,
    required this.viewModel,
    required this.onNewCategory,
  });

  final TransactionFormViewModel viewModel;
  final VoidCallback onNewCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ordered = viewModel.orderedCategories;
    final selectedId = ordered.any((category) => category.id == viewModel.categoryId)
        ? viewModel.categoryId
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Categoría',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonHideUnderline(
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButton<String>(
              key: const Key('transaction_category_dropdown'),
              value: selectedId,
              isExpanded: true,
              hint: Text(
                'Seleccioná una categoría',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              items: ordered
                  .map(
                    (category) => DropdownMenuItem<String>(
                      value: category.id,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            categoryIconData(category.iconKey),
                            size: 18,
                            color: Color(category.colour),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              category.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(growable: false),
              onChanged: viewModel.isBusy
                  ? null
                  : (value) => viewModel.setCategory(value),
            ),
          ),
        ),
        if (ordered.isEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            'Aún no tenés categorías de este tipo. Creá una nueva.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final category in viewModel.quickCategories)
              TransactionQuickCategoryTile(
                key: Key('transaction_quick_category_${category.id}'),
                label: category.name,
                icon: categoryIconData(category.iconKey),
                colour: Color(category.colour),
                selected: category.id == viewModel.categoryId,
                enabled: !viewModel.isBusy,
                onTap: () => viewModel.setCategory(category.id),
              ),
            TransactionQuickCategoryTile(
              key: const Key('transaction_quick_category_new'),
              label: 'Nueva categoría',
              icon: Icons.add_rounded,
              colour: scheme.onSurfaceVariant,
              selected: false,
              enabled: !viewModel.isBusy,
              onTap: onNewCategory,
            ),
          ],
        ),
      ],
    );
  }
}
