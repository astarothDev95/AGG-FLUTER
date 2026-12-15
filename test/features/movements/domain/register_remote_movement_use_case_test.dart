import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/finance/domain/failures/invalid_money_exception.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/failures/invalid_movement_exception.dart';
import 'package:agg/features/movements/domain/repositories/remote_movement_repository.dart';
import 'package:agg/features/movements/domain/use_cases/register_remote_movement_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble escrito a mano del repositorio remoto: anota cada registro pedido.
class _RecordingRemoteMovementRepository implements RemoteMovementRepository {
  final List<Map<String, Object?>> registrations = <Map<String, Object?>>[];

  @override
  Future<RegisteredMovement> register({
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required Money amount,
    String? description,
    required DateTime date,
  }) async {
    registrations.add(<String, Object?>{
      'account_id': accountId,
      'category_id': categoryId,
      'type': type,
      'description': description,
      'amount': amount,
      'date': date,
    });
    return RegisteredMovement(
      id: 'm${registrations.length}',
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      description: description,
      amount: amount,
      date: date,
    );
  }

  @override
  Future<List<RegisteredMovement>> getAll() =>
      throw UnimplementedError('Este doble solo registra movimientos.');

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
      throw UnimplementedError('Este doble solo registra movimientos.');

  @override
  Future<void> deleteById(String id) =>
      throw UnimplementedError('Este doble solo registra movimientos.');
}

Matcher _invalidMovement(String message) => throwsA(
      isA<InvalidMovementException>()
          .having((error) => error.message, 'message', message),
    );

void main() {
  late _RecordingRemoteMovementRepository repository;
  late RegisterRemoteMovementUseCase registerMovement;

  setUp(() {
    repository = _RecordingRemoteMovementRepository();
    registerMovement = RegisterRemoteMovementUseCase(repository);
  });

  test('pasa los identificadores, el tipo, la descripción y el Money exacto',
      () async {
    final date = DateTime(2024, 3, 15, 22, 45);

    final movement = await registerMovement(
      amount: '1500,50',
      accountId: ' a1 ',
      categoryId: 'c1',
      type: CategoryType.income,
      description: '  Sueldo  ',
      date: date,
    );

    expect(repository.registrations, <Map<String, Object?>>[
      <String, Object?>{
        'account_id': 'a1',
        'category_id': 'c1',
        'type': CategoryType.income,
        'description': 'Sueldo',
        'amount': const Money.fromCents(150050),
        'date': DateTime(2024, 3, 15),
      },
    ]);
    expect(movement.id, 'm1');
    expect(movement.accountId, 'a1');
    expect(movement.categoryId, 'c1');
    expect(movement.type, CategoryType.income);
    expect(movement.description, 'Sueldo');
    expect(movement.amount, const Money.fromCents(150050));
    expect(movement.date, DateTime(2024, 3, 15));
  });

  test('una descripción en blanco se guarda como nula', () async {
    final movement = await registerMovement(
      amount: '100',
      accountId: 'a1',
      categoryId: 'c1',
      type: CategoryType.expense,
      description: '   ',
    );

    expect(repository.registrations.single['description'], isNull);
    expect(movement.description, isNull);
  });

  test('usa la fecha actual cuando no se provee', () async {
    final before = DateTime.now();

    final movement = await registerMovement(
      amount: '100',
      accountId: 'a1',
      categoryId: 'c1',
      type: CategoryType.expense,
    );

    expect(
      movement.date.isBefore(DateTime(before.year, before.month, before.day)),
      isFalse,
    );
    expect(movement.date, DateTime(DateTime.now().year, DateTime.now().month,
        DateTime.now().day));
  });

  test('rechaza un monto con separador de miles (1.500) sin registrarlo',
      () async {
    await expectLater(
      registerMovement(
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
    expect(repository.registrations, isEmpty);
  });

  test('rechaza un monto con más de dos decimales (0,001) sin registrarlo',
      () async {
    await expectLater(
      registerMovement(
        amount: '0,001',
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
    expect(repository.registrations, isEmpty);
  });

  test('rechaza texto no numérico, cero y negativos sin registrarlo', () async {
    for (final invalid in <String>['mucho', '0', '-10']) {
      await expectLater(
        registerMovement(
          amount: invalid,
          accountId: 'a1',
          categoryId: 'c1',
          type: CategoryType.expense,
        ),
        throwsA(isA<InvalidMoneyException>()),
      );
    }
    expect(repository.registrations, isEmpty);
  });

  test('rechaza una cuenta vacía', () async {
    await expectLater(
      registerMovement(
        amount: '100',
        accountId: '   ',
        categoryId: 'c1',
        type: CategoryType.expense,
      ),
      _invalidMovement('La cuenta es obligatoria.'),
    );
    expect(repository.registrations, isEmpty);
  });

  test('rechaza una categoría vacía', () async {
    await expectLater(
      registerMovement(
        amount: '100',
        accountId: 'a1',
        categoryId: ' ',
        type: CategoryType.expense,
      ),
      _invalidMovement('La categoría es obligatoria.'),
    );
    expect(repository.registrations, isEmpty);
  });
}
