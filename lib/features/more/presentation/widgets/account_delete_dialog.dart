import 'package:flutter/material.dart';

import '../values/more_messages.dart';

/// Confirmación para eliminar una cuenta (S14).
class AccountDeleteDialog extends StatelessWidget {
  const AccountDeleteDialog({
    super.key,
    required this.accountName,
    required this.onConfirm,
    required this.onCancel,
  });

  final String accountName;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      key: const Key('delete_account_dialog'),
      title: const Text(MoreMessages.accountDeleteTitle),
      content: Text(MoreMessages.accountDeleteBody(accountName)),
      actions: <Widget>[
        TextButton(
          key: const Key('delete_account_cancel'),
          onPressed: onCancel,
          child: const Text(MoreMessages.cancel),
        ),
        TextButton(
          key: const Key('delete_account_confirm'),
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
