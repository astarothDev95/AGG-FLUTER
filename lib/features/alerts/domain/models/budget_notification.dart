/// Notificación lista para entregar al sistema operativo (S10).
class BudgetNotification {
  const BudgetNotification({
    required this.id,
    required this.title,
    required this.body,
  });

  /// Identificador de la notificación en Android.
  final int id;
  final String title;
  final String body;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetNotification &&
          other.id == id &&
          other.title == title &&
          other.body == body;

  @override
  int get hashCode => Object.hash(id, title, body);

  @override
  String toString() =>
      'BudgetNotification(id: $id, title: $title, body: $body)';
}
