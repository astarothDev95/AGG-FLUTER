import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';

/// Crea una categoría personalizada remota del tipo de la transacción (S7).
class CreateTransactionCategoryUseCase {
  const CreateTransactionCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  Future<Category> call({
    required String name,
    required CategoryType type,
    required CategoryIcon iconKey,
    required int colour,
  }) =>
      _repository.create(
        name: name,
        type: type,
        iconKey: iconKey,
        colour: colour,
      );
}
