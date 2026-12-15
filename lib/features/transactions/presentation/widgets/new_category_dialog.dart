import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:flutter/material.dart';

import '../values/category_colors.dart';
import '../view_models/transaction_form_view_model.dart';
import 'category_color_option.dart';
import 'category_icon_option.dart';

/// Diálogo de alta de categoría: nombre, 14 íconos y 6 colores (S7).
class NewCategoryDialog extends StatefulWidget {
  const NewCategoryDialog({super.key, required this.viewModel});

  final TransactionFormViewModel viewModel;

  @override
  State<NewCategoryDialog> createState() => _NewCategoryDialogState();
}

class _NewCategoryDialogState extends State<NewCategoryDialog> {
  final TextEditingController _nameController = TextEditingController();
  CategoryIcon _icon = CategoryIcon.other;
  int _colorIndex = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final created = await widget.viewModel.createCategory(
      name: _nameController.text,
      iconKey: _icon,
      colour: transactionCategoryColors[_colorIndex],
    );
    if (created && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final viewModel = widget.viewModel;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final busy = viewModel.isCreatingCategory;
        final labelStyle =
            theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface);
        return AlertDialog(
          key: const Key('new_category_dialog'),
          title: Text(
            'Nueva categoría',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          content: SizedBox(
            width: 320,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('Nombre de la categoría', style: labelStyle),
                  const SizedBox(height: 6),
                  TextField(
                    key: const Key('new_category_name_field'),
                    controller: _nameController,
                    enabled: !busy,
                    onChanged: (_) => viewModel.clearCategoryDialogError(),
                    decoration: const InputDecoration(hintText: 'Ej. Mascotas'),
                  ),
                  const SizedBox(height: 12),
                  Text('Ícono', style: labelStyle),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      for (final icon in CategoryIcon.values)
                        CategoryIconOption(
                          key: Key('new_category_icon_${icon.name}'),
                          icon: icon,
                          selected: _icon == icon,
                          enabled: !busy,
                          onTap: () => setState(() => _icon = icon),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Color', style: labelStyle),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (var index = 0;
                          index < transactionCategoryColors.length;
                          index++)
                        CategoryColorOption(
                          key: Key('new_category_color_$index'),
                          label: 'Color ${index + 1}',
                          colour: Color(transactionCategoryColors[index]),
                          selected: _colorIndex == index,
                          enabled: !busy,
                          onTap: () => setState(() => _colorIndex = index),
                        ),
                    ],
                  ),
                  if (viewModel.categoryDialogError != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      viewModel.categoryDialogError!,
                      key: const Key('new_category_error'),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.error),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              key: const Key('new_category_cancel_button'),
              onPressed: busy ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              key: const Key('new_category_save_button'),
              onPressed: busy ? null : _save,
              child: Text(busy ? 'Guardando…' : 'Guardar'),
            ),
          ],
        );
      },
    );
  }
}
