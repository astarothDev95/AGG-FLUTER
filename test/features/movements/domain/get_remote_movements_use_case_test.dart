import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';
import 'package:agg/features/movements/domain/use_cases/get_remote_movements_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble escrito a mano del repositorio remoto: responde o falla según se configure.
class _FakeRemoteMovementRepository implements RemoteMovementRepository {
  List<RegisteredMovement> result = const <RegisteredMovement>[];
  RemoteFailure? failure;
  int getAllCalls = 0;

  @override
  Future<List<RegisteredMovement>> getAll() async {
    getAllCalls++;
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    return result;
  }

  @override
  Future<RegisteredMovement> register({
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  }) =>
      throw UnimplementedError('Este doble solo consulta movimientos.');

  @override
  Future<RegisteredMovement> updateById({
    required String id,
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  }) =>
      throw UnimplementedError('Este doble solo consulta movimientos.');

  @override
  Future<void> deleteById(String id) =>
      throw UnimplementedError('Este doble solo consulta movimientos.');
}

void main() {
  late _FakeRemoteMovementRepository repository;
  late GetRemoteMovementsUseCase getMovements;

  setUp(() {
    repository = _FakeRemoteMovementRepository();
    getMovements = GetRemoteMovementsUseCase(repository);
  });

  test('devuelve los movimientos que entrega el repositorio', () async {
    final movement = RegisteredMovement(
      id: 'm1',
      accountId: 'a1',
      categoryId: 'c1',
      type: CategoryType.expense,
      description: 'Almuerzo',
      amount: const Money.fromCents(150050),
      date: DateTime(2024, 3, 15),
    );
    repository.result = <RegisteredMovement>[movement];

    final movements = await getMovements();

    expect(movements, <RegisteredMovement>[movement]);
    expect(repository.getAllCalls, 1);
  });

  test('un fallo de red informa un error reintentable y el reintento trae datos',
      () async {
    repository.failure = const RemoteFailure(RemoteFailure.unreachableMessage);

    await expectLater(
      getMovements(),
      throwsA(
        isA<RemoteFailure>()
            .having(
              (error) => error.message,
              'message',
              RemoteFailure.unreachableMessage,
            )
            .having((error) => error.canRetry, 'canRetry', isTrue),
      ),
    );

    repository
      ..failure = null
      ..result = <RegisteredMovement>[
        RegisteredMovement(
          id: 'm1',
          accountId: 'a1',
          categoryId: 'c1',
          type: CategoryType.income,
          amount: const Money.fromCents(1000),
          date: DateTime(2024, 3, 15),
        ),
      ];

    final movements = await getMovements();

    expect(movements.map((movement) => movement.id), <String>['m1']);
    expect(repository.getAllCalls, 2);
  });
}
