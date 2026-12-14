import 'package:flutter/material.dart';

import 'agg_theme.dart';

/// Icono y color de una categoría de movimiento, equivalentes al mapeo
/// `CategoryIcons.kt` de la app Android original.
///
/// Los movimientos locales guardan la categoría como texto libre; se reconocen
/// los nombres habituales y cualquier otro usa un ícono y color deterministas.
@immutable
class AggCategoryVisual {
  const AggCategoryVisual({required this.icon, required this.color});

  final IconData icon;
  final Color color;
}

const List<(Set<String>, AggCategoryVisual)> _knownCategories =
    <(Set<String>, AggCategoryVisual)>[
  (
    <String>{
      'comida',
      'alimentacion',
      'alimentación',
      'restaurante',
      'almuerzo',
      'cena',
      'desayuno',
      'supermercado',
      'mercado',
    },
    AggCategoryVisual(
      icon: Icons.restaurant_rounded,
      color: AggPalette.categoryOrange,
    ),
  ),
  (
    <String>{
      'transporte',
      'auto',
      'nafta',
      'combustible',
      'colectivo',
      'taxi',
      'uber',
    },
    AggCategoryVisual(
      icon: Icons.directions_car_rounded,
      color: AggPalette.categoryBlue,
    ),
  ),
  (
    <String>{'entretenimiento', 'ocio', 'cine', 'juegos', 'salidas'},
    AggCategoryVisual(
      icon: Icons.sports_esports_rounded,
      color: AggPalette.categoryPurple,
    ),
  ),
  (
    <String>{
      'servicios',
      'luz',
      'agua',
      'gas',
      'internet',
      'telefonia',
      'telefonía',
    },
    AggCategoryVisual(
      icon: Icons.lightbulb_rounded,
      color: AggPalette.categoryYellow,
    ),
  ),
  (
    <String>{'compras', 'ropa', 'tienda'},
    AggCategoryVisual(
      icon: Icons.shopping_cart_rounded,
      color: AggPalette.categoryOrange,
    ),
  ),
  (
    <String>{'salud', 'medico', 'médico', 'farmacia'},
    AggCategoryVisual(
      icon: Icons.favorite_rounded,
      color: AggPalette.categoryPink,
    ),
  ),
  (
    <String>{
      'educacion',
      'educación',
      'estudio',
      'estudios',
      'curso',
      'cursos',
    },
    AggCategoryVisual(
      icon: Icons.school_rounded,
      color: AggPalette.categoryBlue,
    ),
  ),
  (
    <String>{'hogar', 'casa', 'home'},
    AggCategoryVisual(
      icon: Icons.home_rounded,
      color: AggPalette.aggGreen,
    ),
  ),
  (
    <String>{'mascotas', 'pets'},
    AggCategoryVisual(
      icon: Icons.pets_rounded,
      color: AggPalette.aggGreen,
    ),
  ),
  (
    <String>{'viajes', 'viaje', 'vacaciones'},
    AggCategoryVisual(
      icon: Icons.flight_rounded,
      color: AggPalette.categoryTeal,
    ),
  ),
  (
    <String>{'sueldo', 'salario', 'trabajo'},
    AggCategoryVisual(
      icon: Icons.work_rounded,
      color: AggPalette.aggGreen,
    ),
  ),
  (
    <String>{'billetera', 'ahorro', 'ahorros'},
    AggCategoryVisual(
      icon: Icons.account_balance_wallet_rounded,
      color: AggPalette.aggGreen,
    ),
  ),
  (
    <String>{'regalos', 'regalo'},
    AggCategoryVisual(
      icon: Icons.card_giftcard_rounded,
      color: AggPalette.categoryPurple,
    ),
  ),
];

const List<Color> _fallbackColors = <Color>[
  AggPalette.categoryOrange,
  AggPalette.categoryBlue,
  AggPalette.categoryPurple,
  AggPalette.categoryYellow,
  AggPalette.categoryPink,
  AggPalette.categoryTeal,
  AggPalette.categoryGrey,
];

/// Devuelve la insignia visual de [categoryName] con el mismo ícono y paleta
/// que las insignias de la app original.
AggCategoryVisual aggCategoryVisualFor(String categoryName) {
  final normalized = categoryName.trim().toLowerCase();
  for (final entry in _knownCategories) {
    if (entry.$1.contains(normalized)) {
      return entry.$2;
    }
  }
  final hash = normalized.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
  return AggCategoryVisual(
    icon: Icons.more_horiz_rounded,
    color: _fallbackColors[hash % _fallbackColors.length],
  );
}

/// Insignia circular de categoría, equivalente a `CategoryBadge` (42dp por
/// defecto, fondo del color al 12%).
class AggCategoryBadge extends StatelessWidget {
  const AggCategoryBadge({
    super.key,
    required this.categoryName,
    this.size = 42,
    this.semanticLabel,
  });

  final String categoryName;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final visual = aggCategoryVisualFor(categoryName);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: visual.color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        visual.icon,
        size: size * 0.56,
        color: visual.color,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
