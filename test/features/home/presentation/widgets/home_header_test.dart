import 'package:agg/features/home/presentation/widgets/home_header.dart';
import 'package:agg/ui/agg_mark.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra marca, nombre y saludo, y el perfil llama al callback',
      (tester) async {
    var profileTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AggTheme.light(),
        home: Scaffold(
          body: HomeHeader(
            greetingName: 'Danny',
            onProfileTap: () => profileTaps++,
          ),
        ),
      ),
    );

    expect(find.byType(AggMark), findsOneWidget);
    expect(find.text('AGG'), findsOneWidget);
    expect(find.text('Hola, Danny 👋'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home_profile_button')));
    await tester.pump();

    expect(profileTaps, 1);
  });

  testWidgets('sin nombre usa el saludo por defecto', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AggTheme.light(),
        home: Scaffold(
          body: HomeHeader(greetingName: '  ', onProfileTap: () {}),
        ),
      ),
    );

    expect(find.text('Hola, Usuario 👋'), findsOneWidget);
  });
}
