import 'package:agg/features/finance/domain/values/money.dart';

/// Meta de ahorro configurada por el usuario (S9).
class SavingsGoal {
  const SavingsGoal({
    required this.name,
    required this.target,
    required this.createdAt,
  });

  /// Nombre visible de la meta.
  final String name;

  /// Objetivo de ahorro, exacto en [Money].
  final Money target;

  /// Momento en que el servicio creó la fila.
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavingsGoal &&
          other.name == name &&
          other.target == target &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(name, target, createdAt);

  @override
  String toString() =>
      'SavingsGoal(name: $name, target: ${target.format()}, '
      'createdAt: $createdAt)';
}
