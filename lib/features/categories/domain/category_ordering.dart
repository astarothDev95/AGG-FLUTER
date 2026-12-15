import 'entities/category.dart';

/// Ordena [categories] por uso con las reglas de la app original (S7).
///
/// Las categorías personalizadas van primero, ordenadas por uso descendente y
/// luego por nombre; las predefinidas siguen ordenadas por uso descendente y las
/// predefinidas catch-all (`CategoryIcon.other`) quedan al final. Los empates
/// conservan el orden de entrada.
List<Category> orderCategoriesByUsage(
  List<Category> categories,
  Map<String, int> usageByCategoryId,
) {
  int usage(Category category) => usageByCategoryId[category.id] ?? 0;

  final indexed = <({int index, Category category})>[
    for (var i = 0; i < categories.length; i++)
      (index: i, category: categories[i]),
  ];

  final custom = indexed
      .where((entry) => !entry.category.isDefault)
      .toList()
    ..sort((a, b) {
      final byUsage = usage(b.category).compareTo(usage(a.category));
      if (byUsage != 0) {
        return byUsage;
      }
      final byName = a.category.name.compareTo(b.category.name);
      if (byName != 0) {
        return byName;
      }
      return a.index.compareTo(b.index);
    });

  final predefined = indexed
      .where((entry) => entry.category.isDefault)
      .toList()
    ..sort((a, b) {
      final byCatchAll = (a.category.isCatchAllDefault ? 1 : 0)
          .compareTo(b.category.isCatchAllDefault ? 1 : 0);
      if (byCatchAll != 0) {
        return byCatchAll;
      }
      final byUsage = usage(b.category).compareTo(usage(a.category));
      if (byUsage != 0) {
        return byUsage;
      }
      return a.index.compareTo(b.index);
    });

  return <Category>[
    for (final entry in custom) entry.category,
    for (final entry in predefined) entry.category,
  ];
}
