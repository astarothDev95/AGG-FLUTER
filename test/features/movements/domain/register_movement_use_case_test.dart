import 'package:agg/features/movements/domain/entities/movement.dart';
import 'package:agg/features/movements/domain/failures/invalid_movement_exception.dart';
import 'package:agg/features/movements/domain/repositories/movement_repository.dart';
import 'package:agg/features/movements/domain/use_cases/register_movement_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryMovementRepository implements MovementRepository {
  final List<Movement> saved = <Movement>[];

  @override
  Future<List<Movement>> getAll() async =>
      List<Movement>.unmodifiable(saved);

  @override
  Future<void> save(Movement movement) async => saved.add(movement);
}

Matcher _invalidMovement(String message) => throwsA(
      isA<InvalidMovementException>()
          .having((error) => error.message, 'message', message),
    );

void main() {
  late _InMemoryMovementRepository repository;
  late RegisterMovementUseCase registerMovement;

  setUp(() {
    repository = _InMemoryMovementRepository();
    registerMovement = RegisterMovementUseCase(repository);
  });

  test('guarda un movimiento y devuelve cuenta y categoría sin espacios',
      () async {
    final movement = await registerMovement(
      amount: 1500.5,
      account: '  Caja de ahorro ',
      category: ' Comida ',
    );

    expect(movement.amount, 1500.5);
    expect(movement.account, 'Caja de ahorro');
    expect(movement.category, 'Comida');
    expect(repository.saved, <Movement>[movement]);
  });

  test('usa la fecha indicada cuando se provee', () async {
    final date = DateTime(2024, 3, 15);

    final movement = await registerMovement(
      amount: 100,
      account: 'Caja de ahorro',
      category: 'Comida',
      date: date,
    );

    expect(movement.date, date);
  });

  test('usa la fecha actual cuando no se provee', () async {
    final before = DateTime.now();

    final movement = await registerMovement(
      amount: 100,
      account: 'Caja de ahorro',
      category: 'Comida',
    );

    expect(movement.date.isBefore(before), isFalse);
    expect(
      movement.date.difference(DateTime.now()).inMinutes.abs(),
      lessThanOrEqualTo(1),
    );
  });

  test('rechaza un monto menor o igual a cero', () async {
    await expectLater(
      registerMovement(amount: 0, account: 'Caja', category: 'Comida'),
      _invalidMovement('El monto debe ser mayor a cero.'),
    );
    expect(repository.saved, isEmpty);
  });

  test('rechaza un monto que no es un número finito', () async {
    await expectLater(
      registerMovement(amount: double.nan, account: 'Caja', category: 'Comida'),
      _invalidMovement('El monto debe ser mayor a cero.'),
    );
    expect(repository.saved, isEmpty);
  });

  test('rechaza una cuenta vacía', () async {
    await expectLater(
      registerMovement(amount: 100, account: '   ', category: 'Comida'),
      _invalidMovement('La cuenta es obligatoria.'),
    );
    expect(repository.saved, isEmpty);
  });

  test('rechaza una categoría vacía', () async {
    await expectLater(
      registerMovement(amount: 100, account: 'Caja', category: '  '),
      _invalidMovement('La categoría es obligatoria.'),
    );
    expect(repository.saved, isEmpty);
  });
}
