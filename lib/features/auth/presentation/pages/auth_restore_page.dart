import 'package:flutter/material.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('AGG')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(message),
          ],
        ),
      ),
    );
  }
}
