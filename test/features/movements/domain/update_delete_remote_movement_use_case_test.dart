import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/failures/invalid_money_exception.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/failures/invalid_movement_exception.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';
import 'package:agg/features/movements/domain/use_cases/delete_remote_movement_use_case.dart';
import 'package:agg/features/movements/domain/use_cases/update_remote_movement_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble escrito a mano del repositorio remoto: anota actualizaciones y bajas.
class _RecordingRemoteMovementRepository implements RemoteMovementRepository {
  final List<Map<String, Object?>> updates = <Map<String, Object?>>[];
  final List<String> deletes = <String>[];

  @override
  Future<RegisteredMovement> updateById({
    required String id,
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  }) async {
    updates.add(<String, Object?>{
      'id': id,
      'account_id': accountId,
      'category_id': categoryId,
      'type': type,
      'description': description,
      'amount': amount,
      'date': date,
    });
    return RegisteredMovement(
      id: id,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      description: description,
      amount: amount,
      date: date,
    );
  }

  @override
  Future<void> deleteById(String id) async => deletes.add(id);

  @override
  Future<List<RegisteredMovement>> getAll() =>
      throw UnimplementedError('Este doble no consulta.');

  @override
  Future<RegisteredMovement> register({
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  }) =>
      throw UnimplementedError('Este doble no registra.');
}

void main() {
  late _RecordingRemoteMovementRepository repository;
  late UpdateRemoteMovementUseCase updateMovement;
  late DeleteRemoteMovementUseCase deleteMovement;

  setUp(() {
    repository = _RecordingRemoteMovementRepository();
    updateMovement = UpdateRemoteMovementUseCase(repository);
    deleteMovement = DeleteRemoteMovementUseCase(repository);
  });

  test('actualiza un movimiento con Money exacto y descripción normalizada',
      () async {
    final movement = await updateMovement(
      id: ' m1 ',
      amount: '2500,75',
      accountId: ' a2 ',
      categoryId: ' c2 ',
      type: CategoryType.income,
      description: '  Aguinaldo  ',
      date: DateTime(2024, 3, 17, 18, 30),
    );

    expect(repository.updates, <Map<String, Object?>>[
      <String, Object?>{
        'id': 'm1',
        'account_id': 'a2',
        'category_id': 'c2',
        'type': CategoryType.income,
        'description': 'Aguinaldo',
        'amount': const Money.fromCents(250075),
        'date': DateTime(2024, 3, 17),
      },
    ]);
    expect(movement.id, 'm1');
    expect(movement.amount, const Money.fromCents(250075));
    expect(movement.description, 'Aguinaldo');
    expect(movement.date, DateTime(2024, 3, 17));
  });

  test('una descripción en blanco al actualizar se guarda como nula', () async {
    await updateMovement(
      id: 'm1',
      amount: '10',
      accountId: 'a1',
      categoryId: 'c1',
      type: CategoryType.expense,
      description: '  ',
    );

    expect(repository.updates.single['description'], isNull);
  });

  test('rechaza un importe inválido al actualizar sin llamar al repositorio',
      () async {
    await expectLater(
      updateMovement(
        id: 'm1',
        amount: '1.500',
        accountId: 'a1',
        categoryId: 'c1',
        type: CategoryType.expense,
      ),
      throwsA(
        isA<InvalidMoneyException>().having(
          (error) => error.message,
          'message',
          Money.invalidMessage,
        ),
      ),
    );
    expect(repository.updates, isEmpty);
  });

  test('rechaza un id, cuenta o categoría vacíos al actualizar', () async {
    await expectLater(
      updateMovement(
        id: '  ',
        amount: '10',
        accountId: 'a1',
        categoryId: 'c1',
        type: CategoryType.expense,
      ),
      throwsA(isA<InvalidMovementException>()),
    );
    await expectLater(
      updateMovement(
        id: 'm1',
        amount: '10',
        accountId: ' ',
        categoryId: 'c1',
        type: CategoryType.expense,
      ),
      throwsA(isA<InvalidMovementException>()),
    );
    await expectLater(
      updateMovement(
        id: 'm1',
        amount: '10',
        accountId: 'a1',
        categoryId: ' ',
        type: CategoryType.expense,
      ),
      throwsA(isA<InvalidMovementException>()),
    );
    expect(repository.updates, isEmpty);
  });

  test('elimina un movimiento por id normalizado', () async {
    await deleteMovement(id: ' m1 ');

    expect(repository.deletes, <String>['m1']);
  });

  test('rechaza un id vacío al eliminar sin llamar al repositorio', () async {
    await expectLater(
      deleteMovement(id: '  '),
      throwsA(isA<InvalidMovementException>()),
    );
    expect(repository.deletes, isEmpty);
  });
}
