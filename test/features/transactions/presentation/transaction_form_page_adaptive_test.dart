import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/transactions/presentation/widgets/transaction_form_body.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/transaction_doubles.dart';
import 'transaction_form_harness.dart';
import 'transaction_form_page_harness.dart';

const Size _compactPhone = Size(360, 780);
const List<Size> _wideSizes = <Size>[
  Size(780, 360),
  Size(1024, 768),
  Size(1280, 800),
];
const double _formMaxWidth = 560;

TransactionFormHarness _harness() {
  final harness = TransactionFormHarness();
  harness.categories.categories.addAll(<Category>[
    transactionCategory(id: 'e1', name: 'Comida'),
    transactionCategory(id: 'e2', name: 'Transporte'),
    transactionCategory(id: 'e3', name: 'Ocio'),
    transactionCategory(id: 'e4', name: 'Servicios'),
    transactionCategory(id: 'e5', name: 'Otros', iconKey: CategoryIcon.other),
    transactionCategory(id: 'i1', name: 'Sueldo', type: CategoryType.income),
  ]);
  harness.accounts.accounts.add(
    transactionAccount(id: 'a1', name: 'Efectivo'),
  );
  return harness;
}

void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
}

void main() {
  testWidgets('en 360x780 conserva el formulario compacto sin columna ancha',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final theme in <ThemeData>[AggTheme.light(), AggTheme.dark()]) {
      _setSize(tester, _compactPhone);
      final harness = _harness();
      await pumpTransactionForm(tester, harness, theme: theme);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('transaction_form_wide_column')), findsNothing);
      expect(
        tester.getSize(find.byType(TransactionFormBody)).width,
        _compactPhone.width,
      );
      expect(find.byKey(const Key('transaction_amount_field')), findsOneWidget);
    }
  });

  testWidgets(
      'en 780x360, 1024x768 y 1280x800 centra el alta en 560 dp con las fichas '
      'dentro de la columna, sin desbordes en claro y oscuro', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final size in _wideSizes) {
      for (final theme in <ThemeData>[AggTheme.light(), AggTheme.dark()]) {
        _setSize(tester, size);
        final harness = _harness();
        await pumpTransactionForm(tester, harness, theme: theme);

        expect(tester.takeException(), isNull);
        final column = find.byKey(const Key('transaction_form_wide_column'));
        expect(column, findsOneWidget);
        final rect = tester.getRect(column);
        expect(rect.width, lessThanOrEqualTo(_formMaxWidth));
        expect(rect.width, _formMaxWidth);
        expect(rect.center.dx, closeTo(size.width / 2, 0.5));

        expect(
          find.descendant(
            of: column,
            matching: find.byKey(const Key('transaction_amount_field')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: column,
            matching: find.byKey(const Key('transaction_save_button')),
          ),
          findsOneWidget,
        );
        for (final id in <String>['e1', 'e2', 'e3', 'e4', 'new']) {
          final tile =
              find.byKey(Key('transaction_quick_category_$id'));
          if (tile.evaluate().isEmpty) {
            continue;
          }
          final tileRect = tester.getRect(tile);
          expect(tileRect.left, greaterThanOrEqualTo(rect.left - 0.5));
          expect(tileRect.right, lessThanOrEqualTo(rect.right + 0.5));
        }
      }
    }
  });

  testWidgets('en 1024x768 la edición también se centra en 560 dp',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _setSize(tester, const Size(1024, 768));
    final harness = _harness();
    harness.movements.movements.add(
      transactionMovement(
        id: 'm9',
        categoryId: 'e1',
        type: CategoryType.expense,
        cents: 250075,
        accountId: 'a1',
        description: 'Aguinaldo',
        date: DateTime(2026, 4, 17),
      ),
    );
    await pumpTransactionForm(tester, harness, movementId: 'm9');

    expect(tester.takeException(), isNull);
    expect(find.text('Editar transacción'), findsOneWidget);
    final column = find.byKey(const Key('transaction_form_wide_column'));
    expect(column, findsOneWidget);
    expect(tester.getSize(column).width, _formMaxWidth);
    expect(find.text('Aguinaldo'), findsOneWidget);
  });

  testWidgets(
      'en 780x360 con teclado el formulario ancho no desborda y la acción '
      'sigue accesible', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    _setSize(tester, const Size(780, 360));
    final harness = _harness();
    await pumpTransactionForm(tester, harness);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('transaction_form_wide_column')), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('transaction_save_button')),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final saveRect = tester.getRect(
      find.byKey(const Key('transaction_save_button')),
    );
    expect(saveRect.top, greaterThanOrEqualTo(0));
  });
}
