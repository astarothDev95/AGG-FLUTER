import 'dart:async';
import 'dart:io';

import 'package:agg/app.dart';
import 'package:agg/features/auth/domain/entities/auth_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/auth/doubles/auth_doubles.dart';
import '../features/home/doubles/home_doubles.dart';

const Color _aggGreen = Color(0xFF1E8E4E);
const String _aggTagline = 'Finanzas simples, grandes decisiones';

class _PendingRestoreAuthRepository extends FakeAuthRepository {
  final Completer<AuthSession?> restore = Completer<AuthSession?>();

  @override
  Future<AuthSession?> currentSession() {
    currentSessionCalls++;
    return restore.future;
  }
}

Future<void> _pump(WidgetTester tester, FakeAuthRepository auth) async {
  await tester.pumpWidget(
    AggApp(
      authRepository: auth,
      remoteClient: FakeRemoteClient(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el tema de la app usa el verde AGG de la app original',
      (tester) async {
    await _pump(tester, FakeAuthRepository());

    final context = tester.element(find.byType(Scaffold));
    final theme = Theme.of(context);
    expect(theme.colorScheme.primary, _aggGreen);
    expect(theme.colorScheme.surface, const Color(0xFFFBFDF9));
  });

  testWidgets('el acceso muestra la marca, el lema y el logo AGG',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, FakeAuthRepository());

    expect(find.text(_aggTagline), findsOneWidget);
    expect(find.bySemanticsLabel('Logotipo AGG'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);

    await tester.tap(find.byKey(const Key('go_to_sign_up_button')));
    await tester.pumpAndSettle();

    expect(find.text(_aggTagline), findsOneWidget);
    expect(find.bySemanticsLabel('Logotipo AGG'), findsOneWidget);
    expect(find.text('Registro'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('la restauración de sesión mantiene la identidad AGG',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final auth = _PendingRestoreAuthRepository();
    await tester.pumpWidget(
      AggApp(
        authRepository: auth,
        remoteClient: FakeRemoteClient(),
      ),
    );
    await tester.pump();

    expect(find.text('Restaurando sesión…'), findsOneWidget);
    expect(find.text(_aggTagline), findsOneWidget);
    expect(find.bySemanticsLabel('Logotipo AGG'), findsOneWidget);
    auth.restore.complete(null);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  test('el icono de lanzador usa los recursos vectoriales originales', () {
    for (final path in <String>[
      'android/app/src/main/res/drawable/ic_launcher_background.xml',
      'android/app/src/main/res/drawable/ic_launcher_foreground.xml',
      'android/app/src/main/res/drawable/ic_launcher_monochrome.xml',
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: 'falta $path');
    }
  });
}
