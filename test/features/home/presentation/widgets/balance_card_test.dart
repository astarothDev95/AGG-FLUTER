import 'package:agg/features/home/presentation/widgets/balance_card.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app({required bool visible, VoidCallback? onToggle}) => MaterialApp(
      theme: AggTheme.light(),
      home: Scaffold(
        body: BalanceCard(
          balanceCents: 34250,
          amountsVisible: visible,
          onToggleAmounts: onToggle ?? () {},
        ),
      ),
    );

void main() {
  testWidgets('tarjeta verde con balance, leyenda y alternador visible',
      (tester) async {
    var toggles = 0;
    await tester.pumpWidget(_app(visible: true, onToggle: () => toggles++));

    expect(find.text('Balance actual'), findsOneWidget);
    expect(find.text(r'$342.50'), findsOneWidget);
    expect(find.text('Ingresos menos gastos acumulados'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);

    final card = tester.widget<Card>(
      find.byKey(const Key('home_balance_card')),
    );
    expect(card.color, AggTheme.light().colorScheme.primary);

    await tester.tap(find.byKey(const Key('home_toggle_amounts')));
    await tester.pump();
    expect(toggles, 1);
  });

  testWidgets('importes ocultos muestran la máscara y el ojo tachado',
      (tester) async {
    await tester.pumpWidget(_app(visible: false));

    expect(find.text('••••'), findsOneWidget);
    expect(find.text(r'$342.50'), findsNothing);
    expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);
  });
}
