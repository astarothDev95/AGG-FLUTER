import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/budgets/presentation/view_models/budget_view_model.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

import 'budget_fixtures.dart';
import 'budgets_doubles.dart';

Future<BudgetViewModel> _loaded(BudgetHarness harness) async {
  harness.categoryRepository.categories.addAll(<Category>[
    budgetCategory(id: 'food', name: 'Comida'),
    budgetCategory(
      id: 'salary',
      name: 'Sueldo',
      type: CategoryType.income,
      iconKey: CategoryIcon.salary,
    ),
  ]);
  harness.budgetRepository.budgets.addAll(<Budget>[
    budget(id: 'b-general', cents: 50000),
    budget(id: 'b-food', categoryId: 'food', cents: 10000),
  ]);
  final viewModel = harness.buildViewModel();
  await viewModel.load();
  return viewModel;
}

void main() {
  test('edita el general con su importe actual y sólo ofrece egresos',
      () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);

    expect(viewModel.beginEditLimit(), isTrue);
    expect(viewModel.isEditingLimit, isTrue);
    expect(viewModel.editingCategoryId, isNull);
    expect(viewModel.limitDraft, '500.00');
    expect(viewModel.limitError, isNull);

    viewModel.selectBudgetCategory('food');
    expect(viewModel.editingCategoryId, 'food');
    expect(viewModel.limitDraft, '100.00');

    // Categoría de ingreso o inexistente: se ignora y conserva la selección.
    viewModel.selectBudgetCategory('salary');
    expect(viewModel.editingCategoryId, 'food');
    viewModel.selectBudgetCategory('missing');
    expect(viewModel.editingCategoryId, 'food');

    viewModel.selectBudgetCategory(null);
    expect(viewModel.editingCategoryId, isNull);
    expect(viewModel.limitDraft, '500.00');
  });

  test('la validación no aparece antes de guardar y se limpia al editar',
      () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);
    viewModel.beginEditLimit();

    expect(viewModel.limitError, isNull);
    viewModel.setLimitDraft('10');
    expect(viewModel.limitError, isNull);

    for (final invalid in <String>['', '0', '-5', '10,123', 'abc']) {
      viewModel.setLimitDraft(invalid);
      expect(await viewModel.saveLimit(), isFalse, reason: invalid);
      expect(
        viewModel.limitError,
        'Ingresá un importe válido mayor que cero.',
        reason: invalid,
      );
      expect(viewModel.isEditingLimit, isTrue);
      viewModel.setLimitDraft('25');
      expect(viewModel.limitError, isNull, reason: 'limpia al editar $invalid');
    }
    expect(harness.budgetRepository.upsertCalls, isEmpty);
  });

  test('guardar general y categoría hace upsert exacto y recarga los datos',
      () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);

    viewModel.beginEditLimit();
    viewModel.setLimitDraft('750,5');
    expect(await viewModel.saveLimit(), isTrue);

    expect(viewModel.isEditingLimit, isFalse);
    expect(viewModel.limitError, isNull);
    expect(harness.budgetRepository.upsertCalls, <({String? categoryId, Money limit})>[
      (categoryId: null, limit: const Money.fromCents(75050)),
    ]);
    expect(viewModel.data!.generalLimit, const Money.fromCents(75050));
    expect(harness.budgetRepository.budgets.where((b) => b.categoryId == null),
        hasLength(1));

    viewModel.beginEditLimit(categoryId: 'food');
    viewModel.setLimitDraft('120.00');
    expect(await viewModel.saveLimit(), isTrue);

    expect(harness.budgetRepository.upsertCalls.last,
        (categoryId: 'food', limit: const Money.fromCents(12000)));
    expect(viewModel.data!.categoryBudgets.single.limit,
        const Money.fromCents(12000));
    expect(harness.budgetRepository.getAllCalls, 3);
  });

  test('un fallo al guardar conserva el diálogo y muestra el mensaje',
      () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);
    harness.budgetRepository.upsertFailures.add(
      const RemoteFailure(RemoteFailure.unreachableMessage),
    );

    viewModel.beginEditLimit();
    viewModel.setLimitDraft('250.00');
    expect(await viewModel.saveLimit(), isFalse);

    expect(viewModel.isEditingLimit, isTrue);
    expect(viewModel.isSavingLimit, isFalse);
    expect(viewModel.limitError, RemoteFailure.unreachableMessage);
    expect(viewModel.data!.generalLimit, const Money.fromCents(50000));
  });

  test('un fallo no tipado al guardar muestra el texto en voseo', () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);
    harness.budgetRepository.upsertFailures.add(StateError('boom'));

    viewModel.beginEditLimit();
    viewModel.setLimitDraft('250.00');
    expect(await viewModel.saveLimit(), isFalse);
    expect(viewModel.limitError, 'No se pudo guardar. Intentá de nuevo.');
  });

  test('dismiss cierra el diálogo sin guardar', () async {
    final harness = BudgetHarness();
    final viewModel = await _loaded(harness);
    addTearDown(viewModel.dispose);

    viewModel.beginEditLimit();
    viewModel.setLimitDraft('invalid');
    expect(await viewModel.saveLimit(), isFalse);
    viewModel.dismissLimitEditor();
    expect(viewModel.isEditingLimit, isFalse);
    expect(viewModel.limitError, isNull);
    expect(harness.budgetRepository.upsertCalls, isEmpty);
  });
}
