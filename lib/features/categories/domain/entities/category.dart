/// Una categoría del usuario: entidad maestra consultable (S3).
///
/// En la etapa local la categoría era un campo de texto del movimiento; acá es una
/// entidad con identidad propia, referenciada por los movimientos.
class Category {
  const Category({required this.id, required this.name});

  /// Identificador que asigna el servicio remoto.
  final String id;

  /// Nombre de la categoría, tal como la registró el usuario.
  final String name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
