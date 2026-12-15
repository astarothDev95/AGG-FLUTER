/// Tipo de una categoría: egreso o ingreso (S7, S14).
enum CategoryType {
  income,
  expense;

  /// Valor de la columna `type` del esquema remoto.
  String get wireValue => name;

  /// Convierte el valor remoto `income`/`expense` al tipo de dominio.
  static CategoryType fromWire(Object? value) => switch (value) {
        'income' => CategoryType.income,
        'expense' => CategoryType.expense,
        _ => throw ArgumentError.value(value, 'value', 'Tipo inválido'),
      };
}

/// Los 14 íconos disponibles para una categoría (S7).
enum CategoryIcon {
  food,
  transport,
  entertainment,
  services,
  shopping,
  health,
  education,
  home,
  pets,
  travel,
  salary,
  wallet,
  gift,
  other;

  /// Valor de la columna `icon_key` del esquema remoto.
  String get wireValue => name.toUpperCase();

  /// Convierte la clave remota al ícono; una clave desconocida cae en [other].
  static CategoryIcon fromWire(Object? value) {
    for (final icon in CategoryIcon.values) {
      if (icon.wireValue == value) {
        return icon;
      }
    }
    return CategoryIcon.other;
  }
}

/// Una categoría del usuario: entidad maestra consultable (S3).
///
/// En la etapa local la categoría era un campo de texto del movimiento; acá es una
/// entidad con identidad propia, referenciada por los movimientos.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colour,
    required this.isDefault,
  });

  /// Identificador que asigna el servicio remoto.
  final String id;

  /// Nombre de la categoría, tal como la registró el usuario.
  final String name;

  /// Egreso o ingreso; los movimientos sólo aceptan categorías de su tipo.
  final CategoryType type;

  /// Ícono de la categoría; una clave desconocida se mapea a [CategoryIcon.other].
  final CategoryIcon iconKey;

  /// Color ARGB de la categoría (entero de 32 bits sin signo en el servicio).
  final int colour;

  /// `true` si es una de las categorías predefinidas del usuario.
  final bool isDefault;

  /// `true` si es una categoría predefinida de tipo «Otros» (catch-all).
  bool get isCatchAllDefault => isDefault && iconKey == CategoryIcon.other;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          other.id == id &&
          other.name == name &&
          other.type == type &&
          other.iconKey == iconKey &&
          other.colour == colour &&
          other.isDefault == isDefault;

  @override
  int get hashCode =>
      Object.hash(id, name, type, iconKey, colour, isDefault);

  @override
  String toString() =>
      'Category(id: $id, name: $name, type: $type, iconKey: $iconKey, '
      'colour: $colour, isDefault: $isDefault)';
}
