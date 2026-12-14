import 'package:flutter/material.dart';

import '../../../../ui/agg_mark.dart';
import '../widgets/auth_brand.dart';

/// Estado de espera mientras se confirma la sesión guardada (S1, S2).
///
/// Se muestra en lugar de cualquier pantalla protegida para que ninguna se
/// construya antes de saber si hay una sesión válida.
class AuthRestorePage extends StatelessWidget {
  const AuthRestorePage({super.key});

  /// Texto para el usuario mientras se restaura la sesión.
  static const String message = 'Restaurando sesión…';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AggMark(size: 46),
                const SizedBox(height: 12),
                Text(
                  AuthBrand.name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AuthBrand.tagline,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
