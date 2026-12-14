import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/use_cases/register_movement_use_case.dart';
import '../view_models/movements_view_model.dart';
import '../view_models/register_movement_view_model.dart';

/// Pantalla de registro de un movimiento con el formulario redondeado de la
/// app Android original.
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Nuevo movimiento',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const _FieldLabel('Monto'),
            const SizedBox(height: 8),
            TextField(
              key: const Key('movement_amount_field'),
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
              decoration: _fieldDecoration(
                context,
                hintText: '0,00',
                prefixText: r'$ ',
              ),
            ),
            const SizedBox(height: 12),
            const _FieldLabel('Cuenta'),
            const SizedBox(height: 8),
            TextField(
              key: const Key('movement_account_field'),
              controller: _accountController,
              decoration: _fieldDecoration(
                context,
                hintText: 'Ej. Caja de ahorro',
              ),
            ),
            const SizedBox(height: 12),
            const _FieldLabel('Categoría'),
            const SizedBox(height: 8),
            TextField(
              key: const Key('movement_category_field'),
              controller: _categoryController,
              decoration: _fieldDecoration(
                context,
                hintText: 'Ej. Comida',
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.error,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('save_movement_button'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: viewModel.isSaving ? null : _save,
              child: const Text('Guardar movimiento'),
            ),
            const SizedBox(height: 12),
            Text(
              'Los movimientos se guardan solo en este dispositivo. '
              'La sincronización remota llega en la próxima etapa.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface,
          ),
    );
  }
}

InputDecoration _fieldDecoration(
  BuildContext context, {
  String? hintText,
  String? prefixText,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide.none,
  );
  return InputDecoration(
    filled: true,
    fillColor: scheme.surfaceContainer,
    hintText: hintText,
    hintStyle: theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
    ),
    prefixText: prefixText,
    prefixStyle: theme.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurfaceVariant,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: border,
    enabledBorder: border,
    disabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: scheme.primary, width: 1.5),
    ),
  );
}
