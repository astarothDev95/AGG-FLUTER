import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';

import '../entities/registered_movement.dart';
import '../failures/invalid_movement_exception.dart';
import '../repositories/remote_movement_repository.dart';
import '../values/calendar_date.dart';

/// Registra un movimiento en el servicio remoto aplicando las reglas del dominio.
class RegisterRemoteMovementUseCase {
  RegisterRemoteMovementUseCase(this._repository);

  final RemoteMovementRepository _repository;

  /// [amount] es el texto tal como lo escribió el usuario: las reglas de forma y
  /// de rango son las de [Money.parse].
  Future<RegisteredMovement> call({
    required String amount,
    required String accountId,
    required String categoryId,
    required CategoryType type,
    String? description,
    DateTime? date,
  }) async {
    final parsedAmount = Money.parse(amount);
    final normalizedAccountId = accountId.trim();
    if (normalizedAccountId.isEmpty) {
      throw const InvalidMovementException('La cuenta es obligatoria.');
    }
    final normalizedCategoryId = categoryId.trim();
    if (normalizedCategoryId.isEmpty) {
      throw const InvalidMovementException('La categoría es obligatoria.');
    }

    return _repository.register(
      accountId: normalizedAccountId,
      categoryId: normalizedCategoryId,
      type: type,
      description: _normalizeDescription(description),
      amount: parsedAmount,
      date: CalendarDate.fromDateTime(date ?? DateTime.now()),
    );
  }

  static String? _normalizeDescription(String? description) {
    final trimmed = description?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
