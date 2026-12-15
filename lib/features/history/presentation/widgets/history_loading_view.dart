import 'package:flutter/material.dart';

/// Estado de carga del historial (S16).
class HistoryLoadingView extends StatelessWidget {
  const HistoryLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(key: Key('history_loading')),
    );
  }
}
