import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../view_models/movements_view_model.dart';

/// Pantalla de consulta de movimientos.
class MovementsPage extends StatelessWidget {
  const MovementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MovementsViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Movimientos')),
      body: _MovementsBody(viewModel: viewModel),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/registrar'),
        icon: const Icon(Icons.add),
        label: const Text('Registrar movimiento'),
      ),
    );
  }
}

class _MovementsBody extends StatelessWidget {
  const _MovementsBody({required this.viewModel});

  final MovementsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = viewModel.errorMessage;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(error, textAlign: TextAlign.center),
        ),
      );
    }

    if (viewModel.movements.isEmpty) {
      return const Center(child: Text('Todavía no registraste movimientos.'));
    }

    return ListView.separated(
      itemCount: viewModel.movements.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final movement = viewModel.movements[index];
        return ListTile(
          title: Text('${movement.account} · ${movement.category}'),
          subtitle: Text(_formatDate(movement.date)),
          trailing: Text('\$ ${movement.amount.toStringAsFixed(2)}'),
        );
      },
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
