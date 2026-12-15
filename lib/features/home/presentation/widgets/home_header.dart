import 'package:flutter/material.dart';

import '../../../../ui/agg_mark.dart';

/// Cabecera del inicio: marca AGG, saludo y acceso al perfil (S6).
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.greetingName,
    required this.onProfileTap,
  });

  /// Nombre que llega desde la sesión; vacío cae en «Usuario» (S5).
  final String greetingName;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = greetingName.trim().isEmpty ? 'Usuario' : greetingName.trim();

    return Row(
      key: const Key('home_header'),
      children: [
        const AggMark(size: 46),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'AGG',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hola, $name 👋',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          key: const Key('home_profile_button'),
          tooltip: 'Perfil',
          onPressed: onProfileTap,
          icon: Icon(
            Icons.person_rounded,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
