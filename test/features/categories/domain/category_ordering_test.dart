import 'package:agg/features/categories/domain/category_ordering.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:flutter_test/flutter_test.dart';

Category _category({
  required String id,
  required String name,
  bool isDefault = false,
  CategoryIcon iconKey = CategoryIcon.other,
  CategoryType type = CategoryType.expense,
}) =>
    Category(
      id: id,
      name: name,
      type: type,
      iconKey: iconKey,
      colour: 0xFF90A4AE,
      isDefault: isDefault,
    );

void main() {
  test('ordena personalizadas primero por uso, luego por nombre y estables',
      () {
    final c1 = _category(id: 'c1', name: 'Transporte');
    final c2 = _category(id: 'c2', name: 'Comida');
    final c3 = _category(id: 'c3', name: 'Auto');
    final c4 = _category(id: 'c4', name: 'Auto');
    final predefined = _category(
      id: 'd1',
      name: 'Servicios',
      isDefault: true,
      iconKey: CategoryIcon.services,
    );
    final categories = <Category>[c1, c2, c3, c4, predefined];

    final ordered = orderCategoriesByUsage(
      categories,
      <String, int>{'c1': 2, 'c2': 5, 'c3': 2, 'c4': 2, 'd1': 100},
    );

    expect(
      ordered,
      <Category>[c2, c3, c4, c1, predefined],
    );
    // No modifica la lista recibida.
    expect(categories, <Category>[c1, c2, c3, c4, predefined]);
  });

  test('ordena predefinidas por uso y deja las OTHER al final', () {
    final food = _category(
      id: 'd1',
      name: 'Comida',
      isDefault: true,
      iconKey: CategoryIcon.food,
      type: CategoryType.expense,
    );
    final services = _category(
      id: 'd2',
      name: 'Servicios',
      isDefault: true,
      iconKey: CategoryIcon.services,
      type: CategoryType.expense,
    );
    final salary = _category(
      id: 'd3',
      name: 'Sueldo',
      isDefault: true,
      iconKey: CategoryIcon.salary,
      type: CategoryType.income,
    );
    final otherExpense = _category(
      id: 'd4',
      name: 'Otros gastos',
      isDefault: true,
      iconKey: CategoryIcon.other,
      type: CategoryType.expense,
    );
    final otherIncome = _category(
      id: 'd5',
      name: 'Otros ingresos',
      isDefault: true,
      iconKey: CategoryIcon.other,
      type: CategoryType.income,
    );

    final ordered = orderCategoriesByUsage(
      <Category>[otherExpense, food, otherIncome, services, salary],
      <String, int>{
        'd1': 10,
        'd2': 10,
        'd3': 0,
        'd4': 9,
        'd5': 1,
      },
    );

    expect(
      ordered,
      <Category>[food, services, salary, otherExpense, otherIncome],
    );
  });

  test('las categorías sin uso cuentan como cero y conservan su orden', () {
    final first = _category(
      id: 'd1',
      name: 'Comida',
      isDefault: true,
      iconKey: CategoryIcon.food,
    );
    final second = _category(
      id: 'd2',
      name: 'Transporte',
      isDefault: true,
      iconKey: CategoryIcon.transport,
    );

    expect(
      orderCategoriesByUsage(<Category>[first, second], <String, int>{}),
      <Category>[first, second],
    );
  });

  test('conserva el orden de entrada cuando uso y nombre personalizados empatan',
      () {
    final second = _category(id: 'c2', name: 'Mismo nombre');
    final first = _category(id: 'c1', name: 'Mismo nombre');

    expect(
      orderCategoriesByUsage(
        <Category>[second, first],
        <String, int>{'c1': 3, 'c2': 3},
      ),
      <Category>[second, first],
    );
  });
}
