import 'package:flutter/material.dart';

import '../values/app_version.dart';
import '../values/more_messages.dart';

/// Diálogo «Acerca de AGG» con propósito, versión y equipo (S11).
class MoreAboutDialog extends StatelessWidget {
  const MoreAboutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      key: const Key('about_dialog'),
      icon: const Icon(Icons.info_rounded),
      title: const Text(MoreMessages.aboutTitle),
      content: SingleChildScrollView(
        child: Text(
          MoreMessages.aboutBody(AppVersion.current),
          style: theme.textTheme.bodyMedium,
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: const Key('about_close_button'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(MoreMessages.close),
        ),
      ],
    );
  }
}
