import 'package:agg/features/history/domain/use_cases/delete_history_movement_use_case.dart';
import 'package:agg/features/history/domain/use_cases/load_history_use_case.dart';
import 'package:agg/features/history/presentation/pages/history_page.dart';
import 'package:agg/features/history/presentation/view_models/history_view_model.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../doubles/history_doubles.dart';

/// Monta la página real del historial sobre los dobles escritos a mano (S17).
class HistoryPageHarness {
  final HistoryHarness data = HistoryHarness();
  int dataChangedCalls = 0;
  Future<bool> Function(String movementId)? editHandler;

  Widget app({
    ThemeData? theme,
    Widget Function(Widget home)? wrapHome,
  }) {
    final page = HistoryPage(
      onEditMovement: (movementId) async =>
          await editHandler?.call(movementId) ?? false,
      onDataChanged: () => dataChangedCalls++,
    );
    return MultiProvider(
      providers: <SingleChildWidget>[
        Provider<LoadHistoryUseCase>.value(value: data.loadUseCase),
        Provider<DeleteHistoryMovementUseCase>.value(
          value: data.deleteUseCase,
        ),
      ],
      child: MaterialApp(
        theme: theme ?? AggTheme.light(),
        home: wrapHome == null ? page : wrapHome(page),
      ),
    );
  }
}

Future<void> pumpHistory(
  WidgetTester tester,
  HistoryPageHarness harness, {
  ThemeData? theme,
  bool settle = true,
  Widget Function(Widget home)? wrapHome,
}) async {
  await tester.pumpWidget(harness.app(theme: theme, wrapHome: wrapHome));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

HistoryViewModel historyViewModel(WidgetTester tester) =>
    Provider.of<HistoryViewModel>(
      tester.element(find.byType(Scaffold).first),
      listen: false,
    );

Future<void> openActions(WidgetTester tester, String movementId) async {
  await tester.tap(find.byKey(Key('history_actions_$movementId')));
  await tester.pumpAndSettle();
}
