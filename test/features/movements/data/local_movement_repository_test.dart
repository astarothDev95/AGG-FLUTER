import 'package:agg/features/movements/data/datasources/movement_local_data_source.dart';
import 'package:agg/features/movements/data/repositories/local_movement_repository.dart';
import 'package:agg/features/movements/domain/entities/movement.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late LocalMovementRepository repository;

  Movement movement({
    double amount = 1500.5,
    String account = 'Caja de ahorro',
    String category = 'Comida',
  }) =>
      Movement(
        amount: amount,
        date: DateTime(2024, 3, 15),
        account: account,
        category: category,
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
    repository = LocalMovementRepository(MovementLocalDataSource(preferences));
  });

  test('devuelve una lista vacía cuando no hay movimientos guardados',
      () async {
    expect(await repository.getAll(), isEmpty);
  });

  test('guarda un movimiento y lo devuelve al consultar', () async {
    await repository.save(movement());

    expect(await repository.getAll(), <Movement>[movement()]);
  });

  test('persiste el movimiento para una instancia nueva del repositorio',
      () async {
    await repository.save(movement());

    final reopened = LocalMovementRepository(
      MovementLocalDataSource(preferences),
    );

    expect(await reopened.getAll(), <Movement>[movement()]);
  });

  test('conserva los movimientos anteriores y el orden de registro', () async {
    await repository.save(movement(amount: 100, category: 'Comida'));
    await repository.save(movement(amount: 200, category: 'Transporte'));

    expect(await repository.getAll(), <Movement>[
      movement(amount: 100, category: 'Comida'),
      movement(amount: 200, category: 'Transporte'),
    ]);
  });

  test('no borra los datos guardados cuando el contenido es inválido',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      MovementLocalDataSource.storageKey: 'contenido inválido',
    });
    preferences = await SharedPreferences.getInstance();
    repository = LocalMovementRepository(MovementLocalDataSource(preferences));

    await expectLater(repository.getAll(), throwsA(isA<FormatException>()));
    expect(
      preferences.getString(MovementLocalDataSource.storageKey),
      'contenido inválido',
    );
  });
}
