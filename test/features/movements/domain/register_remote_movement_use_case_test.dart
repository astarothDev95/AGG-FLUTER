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
    required double amount,
    required DateTime date,
  }) async {
    registrations.add(<String, Object?>{
      'account_id': accountId,
      'category_id': categoryId,
      'amount': amount,
      'date': date,
    });
    return RegisteredMovement(
      id: 'm${registrations.length}',
      accountId: accountId,
      categoryId: categoryId,
      amount: amount,
      date: date,
    );
  }

  @override
  Future<List<RegisteredMovement>> getAll() =>
      throw UnimplementedError('Este doble solo registra movimientos.');
}

Matcher _invalidMovement(String message) => throwsA(
      isA<InvalidMovementException>()
          .having((error) => error.message, 'message', message),
    );

const String _ambiguousAmountMessage =
    'Ingresá el monto con hasta dos decimales y sin separador de miles, '
    'por ejemplo 123,45.';

void main() {
  late _RecordingRemoteMovementRepository repository;
  late RegisterRemoteMovementUseCase registerMovement;

  setUp(() {
    repository = _RecordingRemoteMovementRepository();
    registerMovement = RegisterRemoteMovementUseCase(repository);
  });

  test('pasa los identificadores de cuenta y categoría al repositorio',
      () async {
    final date = DateTime(2024, 3, 15);

    final movement = await registerMovement(
      amount: '1500,50',
      accountId: ' a1 ',
      categoryId: 'c1',
      date: date,
    );

    expect(repository.registrations, <Map<String, Object?>>[
      <String, Object?>{
        'account_id': 'a1',
        'category_id': 'c1',
        'amount': 1500.5,
        'date': date,
      },
    ]);
    expect(movement.id, 'm1');
    expect(movement.accountId, 'a1');
    expect(movement.categoryId, 'c1');
  });

  test('usa la fecha actual cuando no se provee', () async {
    final before = DateTime.now();

    final movement = await registerMovement(
      amount: '100',
      accountId: 'a1',
      categoryId: 'c1',
    );

    expect(movement.date.isBefore(before), isFalse);
    expect(
      movement.date.difference(DateTime.now()).inMinutes.abs(),
      lessThanOrEqualTo(1),
    );
  });

  test('rechaza un monto con separador de miles (1.500) sin registrarlo',
      () async {
    await expectLater(
      registerMovement(amount: '1.500', accountId: 'a1', categoryId: 'c1'),
      _invalidMovement(_ambiguousAmountMessage),
    );
    expect(repository.registrations, isEmpty);
  });

  test('rechaza un monto con más de dos decimales (0,001) sin registrarlo',
      () async {
    await expectLater(
      registerMovement(amount: '0,001', accountId: 'a1', categoryId: 'c1'),
      _invalidMovement(_ambiguousAmountMessage),
    );
    expect(repository.registrations, isEmpty);
  });

  test('rechaza un monto que no es un número y un monto de cero', () async {
    await expectLater(
      registerMovement(amount: 'mucho', accountId: 'a1', categoryId: 'c1'),
      _invalidMovement('Ingresá un monto válido.'),
    );
    await expectLater(
      registerMovement(amount: '0', accountId: 'a1', categoryId: 'c1'),
      _invalidMovement('El monto debe ser mayor a cero.'),
    );
    expect(repository.registrations, isEmpty);
  });

  test('rechaza una cuenta vacía', () async {
    await expectLater(
      registerMovement(amount: '100', accountId: '   ', categoryId: 'c1'),
      _invalidMovement('La cuenta es obligatoria.'),
    );
    expect(repository.registrations, isEmpty);
  });

  test('rechaza una categoría vacía', () async {
    await expectLater(
      registerMovement(amount: '100', accountId: 'a1', categoryId: ' '),
      _invalidMovement('La categoría es obligatoria.'),
    );
    expect(repository.registrations, isEmpty);
  });
}
