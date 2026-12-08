import 'package:agg/app.dart';
import 'package:agg/features/movements/data/datasources/movement_local_data_source.dart';
import 'package:agg/features/movements/data/repositories/local_movement_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Key _amountField = Key('movement_amount_field');
const Key _accountField = Key('movement_account_field');
const Key _categoryField = Key('movement_category_field');
const Key _saveButton = Key('save_movement_button');

const String _ambiguousAmountMessage =
    'Ingresá el monto con hasta dos decimales y sin separador de miles, '
    'por ejemplo 123,45.';

Future<void> pumpApp(WidgetTester tester) async {
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    AggApp(
      movementRepository: LocalMovementRepository(
        MovementLocalDataSource(preferences),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openForm(WidgetTester tester) async {
  await tester.tap(find.text('Registrar movimiento'));
  await tester.pumpAndSettle();
}

Future<void> fillForm(
  WidgetTester tester, {
  String amount = '1500,50',
  String account = 'Caja de ahorro',
  String category = 'Comida',
}) async {
  await tester.enterText(find.byKey(_amountField), amount);
  await tester.enterText(find.byKey(_accountField), account);
  await tester.enterText(find.byKey(_categoryField), category);
}

Future<void> save(WidgetTester tester) async {
  await tester.tap(find.byKey(_saveButton));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('la consulta arranca sin movimientos', (tester) async {
    await pumpApp(tester);

    expect(find.text('Movimientos'), findsOneWidget);
    expect(find.text('Todavía no registraste movimientos.'), findsOneWidget);
  });

  testWidgets('registra un movimiento con su cuenta y categoría y lo consulta',
      (tester) async {
    await pumpApp(tester);
    await openForm(tester);

    expect(find.text('Nuevo movimiento'), findsOneWidget);

    await fillForm(tester);
    await save(tester);

    expect(find.text('Movimientos'), findsOneWidget);
    expect(find.text('Todavía no registraste movimientos.'), findsNothing);
    expect(find.text('Caja de ahorro · Comida'), findsOneWidget);
    expect(find.text(r'$ 1500.50'), findsOneWidget);
  });

  testWidgets('el movimiento registrado sigue disponible al reabrir la app',
      (tester) async {
    await pumpApp(tester);
    await openForm(tester);
    await fillForm(tester);
    await save(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await pumpApp(tester);

    expect(find.text('Caja de ahorro · Comida'), findsOneWidget);
  });

  testWidgets('rechaza un monto inválido sin registrar el movimiento',
      (tester) async {
    await pumpApp(tester);
    await openForm(tester);

    await fillForm(tester, amount: 'mil pesos');
    await save(tester);

    expect(find.text('Ingresá un monto válido.'), findsOneWidget);
    expect(find.text('Nuevo movimiento'), findsOneWidget);
  });

  testWidgets(
      'rechaza un monto ambiguo con separador de miles (1.500) sin registrarlo',
      (tester) async {
    await pumpApp(tester);
    await openForm(tester);

    await fillForm(tester, amount: '1.500');
    await save(tester);

    expect(find.text(_ambiguousAmountMessage), findsOneWidget);
    expect(find.text('Nuevo movimiento'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Todavía no registraste movimientos.'), findsOneWidget);
  });

  testWidgets(
      'rechaza un monto con más de dos decimales (0,001) sin registrarlo',
      (tester) async {
    await pumpApp(tester);
    await openForm(tester);

    await fillForm(tester, amount: '0,001');
    await save(tester);

    expect(find.text(_ambiguousAmountMessage), findsOneWidget);
    expect(find.text('Nuevo movimiento'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Todavía no registraste movimientos.'), findsOneWidget);
  });

  testWidgets('sigue aceptando un punto como separador decimal (1500.75)',
      (tester) async {
    await pumpApp(tester);
    await openForm(tester);

    await fillForm(tester, amount: '1500.75');
    await save(tester);

    expect(find.text('Movimientos'), findsOneWidget);
    expect(find.text('Caja de ahorro · Comida'), findsOneWidget);
    expect(find.text(r'$ 1500.75'), findsOneWidget);
  });

  testWidgets('rechaza un monto igual a cero', (tester) async {
    await pumpApp(tester);
    await openForm(tester);

    await fillForm(tester, amount: '0');
    await save(tester);

    expect(find.text('El monto debe ser mayor a cero.'), findsOneWidget);
    expect(find.text('Nuevo movimiento'), findsOneWidget);
  });

  testWidgets('exige la cuenta y la categoría', (tester) async {
    await pumpApp(tester);
    await openForm(tester);

    await fillForm(tester, account: '  ', category: '');
    await save(tester);

    expect(find.text('La cuenta es obligatoria.'), findsOneWidget);
    expect(find.text('Nuevo movimiento'), findsOneWidget);
  });
}
