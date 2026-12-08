import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/use_cases/register_movement_use_case.dart';
import '../view_models/movements_view_model.dart';
import '../view_models/register_movement_view_model.dart';

/// Pantalla de registro de un movimiento.
class RegisterMovementPage extends StatelessWidget {
  const RegisterMovementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RegisterMovementViewModel>(
      create: (context) => RegisterMovementViewModel(
        context.read<RegisterMovementUseCase>(),
      ),
      child: const _RegisterMovementView(),
    );
  }
}

class _RegisterMovementView extends StatefulWidget {
  const _RegisterMovementView();

  @override
  State<_RegisterMovementView> createState() => _RegisterMovementViewState();
}

class _RegisterMovementViewState extends State<_RegisterMovementView> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _accountController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final formViewModel = context.read<RegisterMovementViewModel>();
    final movementsViewModel = context.read<MovementsViewModel>();

    final saved = await formViewModel.save(
      amount: _amountController.text,
      account: _accountController.text,
      category: _categoryController.text,
    );
    if (!saved) {
      return;
    }

    await movementsViewModel.load();
    if (!mounted) {
      return;
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RegisterMovementViewModel>();
    final error = viewModel.errorMessage;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo movimiento')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            key: const Key('movement_amount_field'),
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Monto',
              hintText: '0,00',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('movement_account_field'),
            controller: _accountController,
            decoration: const InputDecoration(labelText: 'Cuenta'),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('movement_category_field'),
            controller: _categoryController,
            decoration: const InputDecoration(labelText: 'Categoría'),
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('save_movement_button'),
            onPressed: viewModel.isSaving ? null : _save,
            child: const Text('Guardar movimiento'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Los movimientos se guardan solo en este dispositivo. '
            'La sincronización remota llega en la próxima etapa.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
