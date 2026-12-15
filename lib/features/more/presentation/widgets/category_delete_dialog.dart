import 'package:flutter/material.dart';

import '../values/more_messages.dart';

/// Confirmación para eliminar una categoría personalizada (S11).
class CategoryDeleteDialog extends StatelessWidget {
  const CategoryDeleteDialog({
    super.key,
    required this.categoryName,
    required this.onConfirm,
    required this.onCancel,
  });

  final String categoryName;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      key: const Key('delete_category_dialog'),
      title: const Text(MoreMessages.categoryDeleteTitle),
      content: Text(MoreMessages.categoryDeleteBody(categoryName)),
      actions: <Widget>[
        TextButton(
          key: const Key('delete_category_cancel'),
          onPressed: onCancel,
          child: const Text(MoreMessages.cancel),
        ),
        TextButton(
          key: const Key('delete_category_confirm'),
          onPressed: onConfirm,
          child: Text(
            MoreMessages.delete,
            style: TextStyle(color: scheme.error),
          ),
        ),
      ],
    );
  }
}
