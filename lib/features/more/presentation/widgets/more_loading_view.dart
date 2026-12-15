import 'package:flutter/material.dart';

/// Indicador de carga de una pantalla de Más (S16).
class MoreLoadingView extends StatelessWidget {
  const MoreLoadingView({super.key, required this.indicatorKey});

  final Key indicatorKey;

  @override
  Widget build(BuildContext context) {
    return Center(child: CircularProgressIndicator(key: indicatorKey));
  }
}
