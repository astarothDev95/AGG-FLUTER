import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/transaction_doubles.dart';
import 'transaction_form_harness.dart';
import 'transaction_form_page_harness.dart';

Future<TransactionFormHarness> _harness() async {
  final harness = TransactionFormHarness();
  harness.categories.categories.addAll(<Category>[
    transactionCategory(id: 'e1', name: 'Comida'),
    transactionCategory(id: 'e2', name: 'Transporte'),
    transactionCategory(id: 'e3', name: 'Ocio'),
    transactionCategory(id: 'e4', name: 'Servicios'),
    transactionCategory(id: 'e5', name: 'Otros', iconKey: CategoryIcon.other),
  ]);
  return harness;
}

int _countKeysWithPrefix(String prefix) => find
    .byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> && key.value.startsWith(prefix);
    })
    .evaluate()
    .length;

void main() {
  testWidgets(
      'muestra 4 accesos rápidos más Nueva categoría y el diálogo tiene 14 '
      'íconos y 6 colores; crea la categoría remota y la selecciona',
      (tester) async {
    final harness = await _harness();
    await pumpTransactionForm(tester, harness);

    for (final id in <String>['e1', 'e2', 'e3', 'e4']) {
      expect(find.byKey(Key('transaction_quick_category_$id')), findsOneWidget);
    }
    expect(
      find.byKey(const Key('transaction_quick_category_e5')),
      findsNothing,
    );

    await ensureAndTap(
      tester,
      find.byKey(const Key('transaction_quick_category_new')),
    );

    expect(find.byKey(const Key('new_category_dialog')), findsOneWidget);
    expect(_countKeysWithPrefix('new_category_icon_'), 14);
    expect(_countKeysWithPrefix('new_category_color_'), 6);

    await tester.enterText(
      find.byKey(const Key('new_category_name_field')),
      'Mascotas',
    );
    await ensureAndTap(
      tester,
      find.byKey(const Key('new_category_icon_pets')),
    );
    await ensureAndTap(
      tester,
      find.byKey(const Key('new_category_color_2')),
    );
    await ensureAndTap(
      tester,
      find.byKey(const Key('new_category_save_button')),
    );

    expect(find.byKey(const Key('new_category_dialog')), findsNothing);
    expect(harness.categories.createCalls.single, <String, Object?>{
      'name': 'Mascotas',
      'type': CategoryType.expense,
      'iconKey': CategoryIcon.pets,
      'colour': 0xFFAB47BC,
    });
    expect(
      find.byKey(const Key('transaction_quick_category_category-new-1')),
      findsOneWidget,
    );
    expect(find.text('Mascotas'), findsWidgets);
  });

  testWidgets(
      'el error de Nueva cuenta no aparece antes de enviar y se limpia al '
      'escribir un nombre válido', (tester) async {
    final harness = await _harness();
    await pumpTransactionForm(tester, harness);

    await ensureAndTap(
      tester,
      find.byKey(const Key('transaction_new_account_button')),
    );
    expect(find.byKey(const Key('new_account_error')), findsNothing);

    await ensureAndTap(
      tester,
      find.byKey(const Key('new_account_save_button')),
    );
    expect(
      find.text('Ingresá un nombre para la cuenta.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('new_account_name_field')),
      'Caja',
    );
    await tester.pump();
    expect(find.byKey(const Key('new_account_error')), findsNothing);
  });

  testWidgets(
      'el error de Nueva categoría no aparece antes de enviar y se limpia al '
      'escribir un nombre válido', (tester) async {
    final harness = await _harness();
    await pumpTransactionForm(tester, harness);

    await ensureAndTap(
      tester,
      find.byKey(const Key('transaction_quick_category_new')),
    );
    expect(find.byKey(const Key('new_category_error')), findsNothing);

    await ensureAndTap(
      tester,
      find.byKey(const Key('new_category_save_button')),
    );
    expect(
      find.text('Ingresá un nombre para la categoría.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('new_category_name_field')),
      'Mascotas',
    );
    await tester.pump();
    expect(find.byKey(const Key('new_category_error')), findsNothing);
  });

  testWidgets('el diálogo Nueva cuenta crea la cuenta remota y la selecciona',
      (tester) async {
    final harness = await _harness();
    await pumpTransactionForm(tester, harness);

    await ensureAndTap(
      tester,
      find.byKey(const Key('transaction_new_account_button')),
    );

    expect(find.byKey(const Key('new_account_dialog')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('new_account_name_field')),
      '  Caja de ahorro  ',
    );
    await ensureAndTap(
      tester,
      find.byKey(const Key('new_account_save_button')),
    );

    expect(harness.accounts.createNames, <String>['Caja de ahorro']);
    expect(find.byKey(const Key('new_account_dialog')), findsNothing);
    expect(find.text('Caja de ahorro'), findsOneWidget);
  });
}
