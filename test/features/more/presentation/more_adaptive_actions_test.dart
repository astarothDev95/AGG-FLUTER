import 'package:agg/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/adaptive_more_helpers.dart';

void main() {
  testWidgets('a 1024x768 Acerca de AGG abre y cierra su diálogo',
      (tester) async {
    await pumpAdaptiveMore(
      tester,
      size: const Size(1024, 768),
      location: '/mas',
    );
    await tester.tap(find.byKey(const Key('more_about_item')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('about_dialog')), findsOneWidget);
    expect(find.textContaining('Versión 1.0.0'), findsOneWidget);

    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('about_dialog')), findsNothing);
  });

  testWidgets('a 1024x768 Cerrar sesión cierra la sesión y vuelve a ingresar',
      (tester) async {
    final auth = await pumpAdaptiveMore(
      tester,
      size: const Size(1024, 768),
      location: '/mas',
    );
    await tester.tap(find.byKey(const Key('sign_out_button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(auth.signOutCalls, 1);
    expect(find.byType(SignInPage), findsOneWidget);
  });
}
