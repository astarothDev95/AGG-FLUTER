import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/budgets/domain/entities/savings_goal.dart';
import 'package:agg/features/budgets/presentation/view_models/budget_view_model.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

import 'budgets_doubles.dart';

Future<BudgetViewModel> _loaded(BudgetHarness harness) async {
  harness.savingsGoalRepository.latest = SavingsGoal(
    name: 'Viaje',
    target: const Money.fromCents(100000),
    createdAt: DateTime(2026, 1, 1),
  );
  final viewModel = harness.buildViewModel();
  await viewModel.load();
  return viewModel;
}

void main() {
  test('edita la meta con sus valores actuales', () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);

    expect(viewModel.beginEditGoal(), isTrue);
    expect(viewModel.isEditingGoal, isTrue);
    expect(viewModel.goalNameDraft, 'Viaje');
    expect(viewModel.goalTargetDraft, '1000.00');
    expect(viewModel.goalError, isNull);

    viewModel.dismissGoalEditor();
    expect(viewModel.isEditingGoal, isFalse);
  });

  test('rechaza nombre vacío o monto inválido y limpia al editar', () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);
    viewModel.beginEditGoal();

    expect(viewModel.goalError, isNull);
    viewModel.setGoalNameDraft('   ');
    expect(viewModel.goalError, isNull);

    expect(await viewModel.saveGoal(), isFalse);
    expect(
      viewModel.goalError,
      'Ingresá un nombre y un monto objetivo mayor que cero.',
    );
    viewModel.setGoalNameDraft('Casa');
    expect(viewModel.goalError, isNull);

    for (final invalid in <String>['', '0', '-1', '12,345', 'abc']) {
      viewModel.setGoalNameDraft('Casa');
      viewModel.setGoalTargetDraft(invalid);
      expect(await viewModel.saveGoal(), isFalse, reason: invalid);
      expect(
        viewModel.goalError,
        'Ingresá un nombre y un monto objetivo mayor que cero.',
        reason: invalid,
      );
      viewModel.setGoalTargetDraft('10');
      expect(viewModel.goalError, isNull, reason: 'limpia al editar $invalid');
    }
    expect(harness.savingsGoalRepository.upsertCalls, isEmpty);
    expect(viewModel.isEditingGoal, isTrue);
  });

  test('guarda la meta recortada, recarga y actualiza el avance', () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);

    viewModel.beginEditGoal();
    viewModel.setGoalNameDraft('  Auto nuevo  ');
    viewModel.setGoalTargetDraft('2500,50');
    expect(await viewModel.saveGoal(), isTrue);

    expect(viewModel.isEditingGoal, isFalse);
    expect(harness.savingsGoalRepository.upsertCalls, <({String name, Money target})>[
      (name: 'Auto nuevo', target: const Money.fromCents(250050)),
    ]);
    expect(viewModel.data!.goalName, 'Auto nuevo');
    expect(viewModel.data!.goalProgress!.target,
        const Money.fromCents(250050));
    expect(harness.savingsGoalRepository.getLatestCalls, 2);
  });

  test('un fallo al guardar la meta conserva el diálogo y muestra el error',
      () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);
    harness.savingsGoalRepository.upsertFailures.add(StateError('boom'));

    viewModel.beginEditGoal();
    viewModel.setGoalNameDraft('Casa');
    viewModel.setGoalTargetDraft('500');
    expect(await viewModel.saveGoal(), isFalse);

    expect(viewModel.isEditingGoal, isTrue);
    expect(viewModel.isSavingGoal, isFalse);
    expect(viewModel.goalError,
        'No se pudo guardar la meta. Intentá de nuevo.');
  });

  test('un fallo remoto al guardar la meta muestra su mensaje', () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);
    harness.savingsGoalRepository.upsertFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );

    viewModel.beginEditGoal();
    viewModel.setGoalNameDraft('Casa');
    viewModel.setGoalTargetDraft('500');
    expect(await viewModel.saveGoal(), isFalse);
    expect(viewModel.goalError, RemoteFailure.unreachableMessage);
  });
}
