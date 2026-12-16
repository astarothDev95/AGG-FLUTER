import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../app/doubles/routing_remote_client.dart';
import '../doubles/adaptive_more_helpers.dart';

RoutingRemoteClient _manyCategoriesClient() {
  final now = DateTime.now();
  final categories = <Map<String, Object?>>[];
  final movements = <Map<String, Object?>>[];
  for (var i = 0; i < 12; i++) {
    categories.add(routingCategoryRow(id: 'c$i', name: 'Categoría $i'));
    movements.add(
      routingMovementRow(
        id: 'm$i',
        categoryId: 'c$i',
        type: 'expense',
        amount: '10.00',
        date: DateTime(now.year, now.month, 5),
      ),
    );
  }
  return RoutingRemoteClient(
    rows: <String, List<Map<String, Object?>>>{
      'categories': categories,
      'accounts': <Map<String, Object?>>[
        routingAccountRow(id: 'a1', name: 'Efectivo'),
      ],
      'movements': movements,
    },
  );
}

void main() {
  testWidgets('las dos columnas del resumen ancho desplazan por separado',
      (tester) async {
    await pumpAdaptiveMore(
      tester,
      size: const Size(780, 360),
      location: '/mas/resumen',
      client: _manyCategoriesClient(),
    );
    expect(tester.takeException(), isNull);
    final left = find.descendant(
      of: find.byKey(const Key('summary_wide_left_column')),
      matching: find.byType(Scrollable),
    );
    final right = find.descendant(
      of: find.byKey(const Key('summary_wide_right_column')),
      matching: find.byType(Scrollable),
    );
    final leftState = tester.state<ScrollableState>(left);
    final rightState = tester.state<ScrollableState>(right);
    expect(leftState.position.maxScrollExtent, greaterThan(0));
    expect(rightState.position.maxScrollExtent, greaterThan(0));

    await tester.drag(
      find.byKey(const Key('summary_wide_right_column')),
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();
    expect(rightState.position.pixels, greaterThan(0));
    expect(leftState.position.pixels, 0);

    final rightOffset = rightState.position.pixels;
    await tester.drag(
      find.byKey(const Key('summary_wide_left_column')),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    expect(leftState.position.pixels, greaterThan(0));
    expect(rightState.position.pixels, rightOffset);
    expect(tester.takeException(), isNull);
  });
}
