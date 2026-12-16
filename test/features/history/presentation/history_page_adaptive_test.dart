import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/history/presentation/widgets/history_filter_bar.dart';
import 'package:agg/features/history/presentation/widgets/history_list_view.dart';
import 'package:agg/features/history/presentation/widgets/history_month_header.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/history_doubles.dart';
import 'history_page_harness.dart';

const Size _compactPhone = Size(360, 780);
const List<Size> _wideSizes = <Size>[
  Size(780, 360),
  Size(1024, 768),
  Size(1280, 800),
];
const double _historyMaxWidth = 720;

HistoryPageHarness _harness() {
  final harness = HistoryPageHarness();
  harness.data.categoryRepository.categories
      .add(historyCategory(id: 'food', name: 'Comida'));
  harness.data.accountRepository.accounts
      .add(historyAccount(id: 'a1', name: 'Efectivo'));
  harness.data.movementRepository.movements.addAll(<RegisteredMovement>[
    historyMovement(
      id: 'm1',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 1500,
      description: 'Almuerzo',
      date: DateTime(2026, 12, 15),
    ),
    historyMovement(
      id: 'm2',
      categoryId: 'food',
      type: CategoryType.expense,
      cents: 2500,
      description: 'Cena',
      date: DateTime(2026, 11, 2),
    ),
  ]);
  return harness;
}

void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
}

void main() {
  testWidgets('en 360x780 conserva el diseño compacto sin columna ancha',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final theme in <ThemeData>[AggTheme.light(), AggTheme.dark()]) {
      _setSize(tester, _compactPhone);
      final harness = _harness();
      await pumpHistory(tester, harness, theme: theme);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('history_wide_column')), findsNothing);
      expect(
        tester.getSize(find.byType(HistoryFilterBar)).width,
        _compactPhone.width,
      );
      expect(find.byKey(const Key('history_row_m1')), findsOneWidget);
    }
  });

  testWidgets(
      'en 780x360, 1024x768 y 1280x800 centra el historial en 720 dp con '
      'encabezados y filas alineados, sin desbordes en claro y oscuro',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final size in _wideSizes) {
      for (final theme in <ThemeData>[AggTheme.light(), AggTheme.dark()]) {
        _setSize(tester, size);
        final harness = _harness();
        await pumpHistory(tester, harness, theme: theme);

        expect(tester.takeException(), isNull);
        final column = find.byKey(const Key('history_wide_column'));
        expect(column, findsOneWidget);
        final rect = tester.getRect(column);
        expect(rect.width, lessThanOrEqualTo(_historyMaxWidth));
        expect(rect.width, _historyMaxWidth);
        expect(rect.center.dx, closeTo(size.width / 2, 0.5));

        expect(
          find.descendant(
            of: column,
            matching: find.byType(HistoryFilterBar),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: column,
            matching: find.byKey(const Key('history_row_m1')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: column,
            matching: find.byType(HistoryListView),
          ),
          findsOneWidget,
        );

        final headerRect =
            tester.getRect(find.byType(HistoryMonthHeader).first);
        final rowRect =
            tester.getRect(find.byKey(const Key('history_row_m1')));
        expect(headerRect.left, closeTo(rowRect.left, 0.5));
        expect(headerRect.right, closeTo(rowRect.right, 0.5));
        expect(headerRect.left, greaterThanOrEqualTo(rect.left));
        expect(headerRect.right, lessThanOrEqualTo(rect.right));
      }
    }
  });

  testWidgets('en 780x360 la lista ancha sigue desplazándose por completo',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _setSize(tester, const Size(780, 360));
    final harness = _harness();
    await pumpHistory(tester, harness);

    expect(tester.takeException(), isNull);
    final list = find.byKey(const Key('history_list'));
    expect(list, findsOneWidget);
    expect(find.byKey(const Key('history_row_m2')), findsOneWidget);
    await tester.drag(list, const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
