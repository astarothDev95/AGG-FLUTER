import 'dart:ui' as ui;

import 'package:agg/app.dart';
import 'package:agg/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:agg/features/auth/domain/use_cases/sign_up_use_case.dart';
import 'package:agg/features/auth/presentation/pages/auth_restore_page.dart';
import 'package:agg/features/auth/presentation/pages/sign_in_page.dart';
import 'package:agg/features/auth/presentation/pages/sign_up_page.dart';
import 'package:agg/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:agg/ui/agg_mark.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../features/auth/doubles/auth_doubles.dart';
import '../features/home/doubles/home_doubles.dart';

void main() {
  group('AggTheme', () {
    test('expone la paleta clara exacta de la app original', () {
      final theme = AggTheme.light();
      final scheme = theme.colorScheme;
      expect(theme.useMaterial3, isTrue);
      expect(scheme.brightness, Brightness.light);
      expect(scheme.primary, const Color(0xFF1E8E4E));
      expect(scheme.onPrimary, const Color(0xFFFFFFFF));
      expect(scheme.primaryContainer, const Color(0xFFD6F2E0));
      expect(scheme.onPrimaryContainer, const Color(0xFF146B3A));
      expect(scheme.secondary, const Color(0xFF146B3A));
      expect(scheme.secondaryContainer, const Color(0xFFD6F2E0));
      expect(scheme.onSecondaryContainer, const Color(0xFF146B3A));
      expect(scheme.tertiary, const Color(0xFF42A5F5));
      expect(scheme.error, const Color(0xFFE53935));
      expect(scheme.surface, const Color(0xFFFBFDF9));
      expect(scheme.onSurface, const Color(0xFF191C1A));
      expect(scheme.surfaceContainer, const Color(0xFFF2F5F2));
      expect(scheme.surfaceContainerLowest, const Color(0xFFFFFFFF));
      expect(scheme.surfaceContainerLow, const Color(0xFFF8FAF8));
      expect(scheme.surfaceContainerHigh, const Color(0xFFECF1ED));
      expect(scheme.surfaceContainerHighest, const Color(0xFFE4EAE5));
      // ignore: deprecated_member_use
      expect(scheme.surfaceVariant, const Color(0xFFE4EAE5));
      expect(scheme.onSurfaceVariant, const Color(0xFF545E56));
      expect(scheme.outline, const Color(0xFFC6CEC8));
      expect(scheme.outlineVariant, const Color(0xFFDEE5DF));
      expect(scheme.inverseSurface, const Color(0xFF2A302B));
      expect(scheme.onInverseSurface, const Color(0xFFF2F5F2));
      expect(scheme.inversePrimary, const Color(0xFF9FD8B4));
    });

    test('expone la paleta oscura exacta de la app original', () {
      final theme = AggTheme.dark();
      final scheme = theme.colorScheme;
      expect(scheme.brightness, Brightness.dark);
      expect(scheme.primary, const Color(0xFF9FD8B4));
      expect(scheme.onPrimary, const Color(0xFF0E4A28));
      expect(scheme.primaryContainer, const Color(0xFF0E4A28));
      expect(scheme.onPrimaryContainer, const Color(0xFFD6F2E0));
      expect(scheme.secondary, const Color(0xFF9FD8B4));
      expect(scheme.secondaryContainer, const Color(0xFF0E4A28));
      expect(scheme.onSecondaryContainer, const Color(0xFFD6F2E0));
      expect(scheme.tertiary, const Color(0xFF42A5F5));
      expect(scheme.error, const Color(0xFFFF8A80));
      expect(scheme.surfaceContainerLowest, const Color(0xFF0B0F0C));
      expect(scheme.surfaceContainerLow, const Color(0xFF141A15));
      expect(scheme.surfaceContainer, const Color(0xFF191F1A));
      expect(scheme.surfaceContainerHigh, const Color(0xFF232A24));
      expect(scheme.surfaceContainerHighest, const Color(0xFF2E352F));
      // ignore: deprecated_member_use
      expect(scheme.surfaceVariant, const Color(0xFF404942));
      expect(scheme.onSurfaceVariant, const Color(0xFFBFC9C1));
      expect(scheme.outline, const Color(0xFF89938B));
      expect(scheme.outlineVariant, const Color(0xFF404942));
      expect(scheme.inverseSurface, const Color(0xFFF2F5F2));
      expect(scheme.onInverseSurface, const Color(0xFF2A302B));
    });

    test('expone colores semánticos y tipografía originales', () {
      final light = AggTheme.light();
      final dark = AggTheme.dark();

      expect(light.extension<AggColors>()!.income, const Color(0xFF2E9E57));
      expect(light.extension<AggColors>()!.expense, const Color(0xFFE53935));
      expect(dark.extension<AggColors>()!.income, const Color(0xFF6FD495));
      expect(dark.extension<AggColors>()!.expense, const Color(0xFFFF8A80));
      expect(
        light.extension<AggColors>()!.onCategorySwatch,
        const Color(0xFFFFFFFF),
      );

      final text = light.textTheme;
      expect(text.displaySmall!.fontSize, 34);
      expect(text.displaySmall!.fontWeight, FontWeight.w700);
      expect(text.displaySmall!.height, closeTo(40 / 34, 0.001));
      expect(text.headlineSmall!.fontSize, 22);
      expect(text.headlineSmall!.fontWeight, FontWeight.w600);
      expect(text.headlineSmall!.height, closeTo(28 / 22, 0.001));
      expect(text.titleMedium!.fontSize, 16);
      expect(text.titleMedium!.fontWeight, FontWeight.w600);
      expect(text.titleMedium!.height, closeTo(24 / 16, 0.001));
      expect(text.titleMedium!.letterSpacing, 0.15);
      expect(text.bodyLarge!.fontSize, 16);
      expect(text.bodyLarge!.fontWeight, FontWeight.w400);
      expect(text.bodyLarge!.height, closeTo(24 / 16, 0.001));
      expect(text.bodyLarge!.letterSpacing, 0.5);
      expect(text.labelSmall!.fontSize, 11);
      expect(text.labelSmall!.fontWeight, FontWeight.w500);
      expect(text.labelSmall!.height, closeTo(16 / 11, 0.001));
      expect(text.labelSmall!.letterSpacing, 0.5);
    });

    testWidgets('ambas ramas de la app aplican el tema AGG',
        (tester) async {
      await tester.pumpWidget(
        AggApp(
          authRepository: FakeAuthRepository(session: testSession),
          remoteClient: FakeRemoteClient(),
        ),
      );
      await tester.pumpAndSettle();
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme!.colorScheme.primary, const Color(0xFF1E8E4E));
      expect(app.darkTheme!.colorScheme.primary, const Color(0xFF9FD8B4));
      expect(app.themeMode, ThemeMode.system);

      await tester.pumpWidget(
        const AggConfigurationErrorApp(message: 'Falta configuración'),
      );
      await tester.pumpAndSettle();
      final errorApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(errorApp.theme!.colorScheme.primary, const Color(0xFF1E8E4E));
      expect(errorApp.darkTheme!.colorScheme.primary, const Color(0xFF9FD8B4));
    });
  });

  group('AggMark', () {
    testWidgets('mide 46 por defecto y respeta size', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              AggMark(),
              AggMark(key: Key('custom_mark'), size: 72),
            ],
          ),
        ),
      );

      expect(tester.getSize(find.byType(AggMark).first), const Size(46, 46));
      expect(tester.getSize(find.byKey(const Key('custom_mark'))),
          const Size(72, 72));
      expect(find.bySemanticsLabel('Logotipo AGG'), findsNWidgets(2));
      semantics.dispose();
    });

    testWidgets('pinta el vector exacto de ic_agg_mark.xml', (tester) async {
      const key = Key('mark_boundary');
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: AggMark(size: 108),
            ),
          ),
        ),
      );

      final boundary =
          tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final raw = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes =
            await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        return bytes!.buffer.asUint8List();
      });
      final data = raw!;
      final counts = <int, int>{};
      for (var i = 0; i < data.length; i += 4) {
        final color = (data[i] << 24) |
            (data[i + 1] << 16) |
            (data[i + 2] << 8) |
            data[i + 3];
        counts[color] = (counts[color] ?? 0) + 1;
      }

      const leftLeaf = 0x4CAF50FF;
      const rightLeafAndStem = 0x2E7D32FF;
      const centerLeaf = 0x7CC47FFF;
      const vein = 0xFFFFFFFF;
      expect(counts[leftLeaf] ?? 0, greaterThan(50));
      expect(counts[rightLeafAndStem] ?? 0, greaterThan(50));
      expect(counts[centerLeaf] ?? 0, greaterThan(50));
      expect(counts[vein] ?? 0, greaterThan(10));
    });
  });

  group('Acceso AGG', () {
    testWidgets('los campos, botones y navegación se conservan',
        (tester) async {
      final auth = FakeAuthRepository();
      final viewModel = AuthViewModel(
        SignInUseCase(auth),
        SignUpUseCase(auth),
        auth,
      );
      addTearDown(viewModel.dispose);
      await tester.pumpWidget(
        AggApp(
          authRepository: auth,
          remoteClient: FakeRemoteClient(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('sign_in_email_field')), findsOneWidget);
      expect(find.byKey(const Key('sign_in_password_field')), findsOneWidget);
      expect(find.byKey(const Key('sign_in_button')), findsOneWidget);
      expect(find.byKey(const Key('go_to_sign_up_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();
      expect(find.text('Ingresá tu correo electrónico.'), findsOneWidget);
      expect(auth.signInCalls, 0);

      await tester.tap(find.byKey(const Key('go_to_sign_up_button')));
      await tester.pumpAndSettle();
      expect(find.text('Registro'), findsOneWidget);
      expect(find.byKey(const Key('sign_up_name_field')), findsOneWidget);
      expect(find.byKey(const Key('sign_up_email_field')), findsOneWidget);
      expect(find.byKey(const Key('sign_up_password_field')), findsOneWidget);
      expect(find.text('Al menos 6 caracteres'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('go_to_sign_in_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('go_to_sign_in_button')));
      await tester.pumpAndSettle();
      expect(find.text('Iniciar sesión'), findsOneWidget);
    });

    testWidgets('el inicio de sesión en modo oscuro usa el tema AGG oscuro',
        (tester) async {
      final auth = FakeAuthRepository();
      final viewModel = AuthViewModel(
        SignInUseCase(auth),
        SignUpUseCase(auth),
        auth,
      );
      addTearDown(viewModel.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AggTheme.dark(),
          home: ChangeNotifierProvider<AuthViewModel>.value(
            value: viewModel,
            child: const SignInPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(SignInPage));
      expect(Theme.of(context).colorScheme.primary, const Color(0xFF9FD8B4));
      expect(Theme.of(context).colorScheme.brightness, Brightness.dark);
    });

    testWidgets('teclado móvil: inicio de sesión, registro y restauración '
        'no desbordan y mantienen accesible la acción', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final auth = FakeAuthRepository();
      final viewModel = AuthViewModel(
        SignInUseCase(auth),
        SignUpUseCase(auth),
        auth,
      );
      addTearDown(viewModel.dispose);

      Future<void> pumpWithKeyboard(Widget page, {bool settle = true}) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AggTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 640),
                viewInsets: EdgeInsets.only(bottom: 280),
              ),
              child: ChangeNotifierProvider<AuthViewModel>.value(
                value: viewModel,
                child: page,
              ),
            ),
          ),
        );
        if (settle) {
          await tester.pumpAndSettle();
        } else {
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
      }

      await pumpWithKeyboard(const SignInPage());
      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(const Key('sign_in_button'))).bottom,
        lessThanOrEqualTo(360),
      );

      await pumpWithKeyboard(const SignUpPage());
      await tester.ensureVisible(find.byKey(const Key('sign_up_button')));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(const Key('sign_up_button'))).bottom,
        lessThanOrEqualTo(360),
      );

      await pumpWithKeyboard(const AuthRestorePage(), settle: false);
      expect(find.text('Restaurando sesión…'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
