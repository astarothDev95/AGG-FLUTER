import 'dart:async';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/more/domain/models/delete_outcome.dart';
import 'package:agg/features/more/presentation/view_models/categories_view_model.dart';
import 'package:agg/features/transactions/domain/use_cases/create_transaction_category_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/more_fakes.dart';

const Category _food = Category(
  id: 'c1',
  name: 'Comida',
  type: CategoryType.expense,
  iconKey: CategoryIcon.food,
  colour: 0xFFF5A623,
  isDefault: true,
);

const Category _pets = Category(
  id: 'c2',
  name: 'Mascotas',
  type: CategoryType.expense,
  iconKey: CategoryIcon.pets,
  colour: 0xFF008C5A,
  isDefault: false,
);

const Category _salary = Category(
  id: 'c3',
  name: 'Sueldo',
  type: CategoryType.income,
  iconKey: CategoryIcon.salary,
  colour: 0xFF008C5A,
  isDefault: true,
);

CategoriesViewModel _viewModel(FakeMoreCategoryRepository repository) =>
    CategoriesViewModel(
      categories: repository,
      createCategory: CreateTransactionCategoryUseCase(repository),
    );

void main() {
  test('carga con estado de carga y filtra por el tipo seleccionado',
      () async {
    final gate = Completer<void>();
    final repository = FakeMoreCategoryRepository()
      ..getAllGate = gate
      ..categories.addAll(<Category>[_food, _pets, _salary]);
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);

    expect(viewModel.status, MoreStatus.loading);
    final pending = viewModel.load();
    expect(viewModel.status, MoreStatus.loading);
    gate.complete();
    await pending;

    expect(viewModel.status, MoreStatus.data);
    expect(
      viewModel.visibleCategories.map((category) => category.id),
      <String>['c1', 'c2'],
    );

    viewModel.selectType(CategoryType.income);
    expect(
      viewModel.visibleCategories.map((category) => category.id),
      <String>['c3'],
    );

    viewModel.selectType(CategoryType.expense);
    expect(viewModel.visibleCategories, hasLength(2));
  });

  test('sin categorías queda en estado vacío', () async {
    final viewModel = _viewModel(FakeMoreCategoryRepository());
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, MoreStatus.empty);
    expect(viewModel.categories, isEmpty);
  });

  test('error de carga muestra el mensaje remoto y el reintento recupera',
      () async {
    final repository = FakeMoreCategoryRepository()
      ..getAllFailures.add(const RemoteFailure(RemoteFailure.unreachableMessage))
      ..categories.add(_food);
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, MoreStatus.error);
    expect(viewModel.errorMessage, RemoteFailure.unreachableMessage);

    await viewModel.load();
    expect(viewModel.status, MoreStatus.data);
    expect(viewModel.categories, hasLength(1));
    expect(repository.getAllCalls, 2);
  });

  test('crea una categoría del tipo indicado y la agrega a la lista',
      () async {
    final repository = FakeMoreCategoryRepository()..categories.add(_food);
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final created = await viewModel.createCategory(
      name: 'Viajes',
      type: CategoryType.income,
      iconKey: CategoryIcon.travel,
      colour: 0xFFAB47BC,
    );

    expect(created.type, CategoryType.income);
    expect(repository.createCalls.single, <String, Object?>{
      'name': 'Viajes',
      'type': CategoryType.income,
      'iconKey': CategoryIcon.travel,
      'colour': 0xFFAB47BC,
    });
    expect(viewModel.categories.map((category) => category.name), contains('Viajes'));
    expect(viewModel.status, MoreStatus.data);
  });

  test('eliminar una categoría personalizada informa categoría eliminada',
      () async {
    final repository =
        FakeMoreCategoryRepository()..categories.addAll(<Category>[_food, _pets]);
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final outcome = await viewModel.deleteCategory('c2');

    expect(outcome.result, MoreDeleteResult.deleted);
    expect(outcome.message, 'Categoría eliminada');
    expect(outcome.canRetry, isFalse);
    expect(repository.deleteCalls, <String>['c2']);
    expect(viewModel.categories.map((category) => category.id), <String>['c1']);
  });

  test('una categoría predefinida no se elimina ni toca el repositorio',
      () async {
    final repository = FakeMoreCategoryRepository()..categories.add(_food);
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final outcome = await viewModel.deleteCategory('c1');

    expect(outcome.result, MoreDeleteResult.isDefault);
    expect(
      outcome.message,
      'Las categorías predefinidas no se pueden eliminar.',
    );
    expect(repository.deleteCalls, isEmpty);
  });

  test('una categoría en uso conserva su mensaje exacto sin reintento',
      () async {
    final repository = FakeMoreCategoryRepository()
      ..categories.add(_pets)
      ..deleteFailures.add(const RemoteInUseFailure());
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final outcome = await viewModel.deleteCategory('c2');

    expect(outcome.result, MoreDeleteResult.inUse);
    expect(
      outcome.message,
      'No se puede eliminar: tiene transacciones registradas.',
    );
    expect(outcome.canRetry, isFalse);
    expect(viewModel.categories, hasLength(1));
  });

  test('un fallo remoto muestra el mensaje tipado y permite reintentar',
      () async {
    final repository = FakeMoreCategoryRepository()
      ..categories.add(_pets)
      ..deleteFailures.add(
        const RemoteFailure(
          RemoteFailure.unreachableMessage,
          canRetry: true,
        ),
      );
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final failed = await viewModel.deleteCategory('c2');
    expect(failed.result, MoreDeleteResult.failed);
    expect(failed.message, RemoteFailure.unreachableMessage);
    expect(failed.canRetry, isTrue);

    final retried = await viewModel.deleteCategory('c2');
    expect(retried.result, MoreDeleteResult.deleted);
  });

  test('un rechazo sin reintento informa el mensaje tipado', () async {
    final repository = FakeMoreCategoryRepository()
      ..categories.add(_pets)
      ..deleteFailures.add(const RemotePermissionFailure());
    final viewModel = _viewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final outcome = await viewModel.deleteCategory('c2');
    expect(outcome.result, MoreDeleteResult.failed);
    expect(outcome.message, RemoteFailure.rejectedMessage);
    expect(outcome.canRetry, isFalse);
  });
}
