import 'package:agg/app.dart';
import 'package:agg/ui/agg_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/auth/doubles/auth_doubles.dart';
import '../features/home/doubles/home_doubles.dart';

const String _categoryTitle = 'Gastos por categoría';

Color? _renderedTextColor(WidgetTester tester, Finder finder) {
  final richText = tester.widget<RichText>(
    find.descendant(of: finder, matching: find.byType(RichText)),
  );
  return richText.text.style?.color;
}

FakeRemoteClient _homeRemoteClient() {
  final now = DateTime.now();
  return FakeRemoteClient(
    rows: <String, List<Map<String, Object?>>>{
      'categories': <Map<String, Object?>>[
        categoryRow(id: 'food', name: 'Comida', type: 'expense'),
      ],
      'movements': <Map<String, Object?>>[
        movementRow(
          id: 'm1',
          categoryId: 'food',
          type: 'expense',
          amount: '1500.50',
          date: DateTime(now.year, now.month, 2),
        ),
      ],
    },
  );
}

Future<void> _pumpSignedIn(WidgetTester tester) async {
  await tester.pumpWidget(
    AggApp(
      authRepository: FakeAuthRepository(session: testSession),
      remoteClient: _homeRemoteClient(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Contraste de títulos normales', () {
    test('los estilos sobrescritos usan onSurface en claro y oscuro', () {
      final light = AggTheme.light();
      final dark = AggTheme.dark();

      final overriddenLight = <String, TextStyle?>{
        'displaySmall': light.textTheme.displaySmall,
        'headlineSmall': light.textTheme.headlineSmall,
        'titleMedium': light.textTheme.titleMedium,
        'bodyLarge': light.textTheme.bodyLarge,
        'labelSmall': light.textTheme.labelSmall,
      };
      final overriddenDark = <String, TextStyle?>{
        'displaySmall': dark.textTheme.displaySmall,
        'headlineSmall': dark.textTheme.headlineSmall,
        'titleMedium': dark.textTheme.titleMedium,
        'bodyLarge': dark.textTheme.bodyLarge,
        'labelSmall': dark.textTheme.labelSmall,
      };
      overriddenLight.forEach((name, style) {
        expect(
          style!.color,
          light.colorScheme.onSurface,
          reason: 'claro $name',
        );
      });
      overriddenDark.forEach((name, style) {
        expect(
          style!.color,
          dark.colorScheme.onSurface,
          reason: 'oscuro $name',
        );
      });
      expect(light.textTheme.titleMedium!.color, const Color(0xFF191C1A));
      expect(dark.textTheme.titleMedium!.color, const Color(0xFFE6E1E5));
    });

    testWidgets(
        'el título de categorías usa onSurface sobre fondo claro y conserva la tarjeta verde',
        (tester) async {
      await _pumpSignedIn(tester);
      final context = tester.element(find.text(_categoryTitle));
      final scheme = Theme.of(context).colorScheme;

      expect(
        _renderedTextColor(tester, find.text(_categoryTitle)),
        scheme.onSurface,
      );
      expect(
        _renderedTextColor(
          tester,
          find.descendant(
            of: find.byKey(const Key('home_balance_card')),
            matching: find.text(r'-$1,500.50'),
          ),
        ),
        scheme.onPrimary,
      );
    });

    testWidgets(
        'en modo oscuro el título usa onSurface oscuro y la tarjeta verde mantiene su contraste',
        (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await _pumpSignedIn(tester);
      final context = tester.element(find.text(_categoryTitle));
      final scheme = Theme.of(context).colorScheme;

      expect(scheme.brightness, Brightness.dark);
      expect(
        _renderedTextColor(tester, find.text(_categoryTitle)),
        const Color(0xFFE6E1E5),
      );
      expect(
        _renderedTextColor(tester, find.text(_categoryTitle)),
        scheme.onSurface,
      );
      final balanceText = find.descendant(
        of: find.byKey(const Key('home_balance_card')),
        matching: find.text(r'-$1,500.50'),
      );
      expect(_renderedTextColor(tester, balanceText), const Color(0xFF0E4A28));
      expect(_renderedTextColor(tester, balanceText), scheme.onPrimary);
    });
  });

  group('Banner DEBUG', () {
    testWidgets('se oculta en la app con sesión y en la rama de configuración',
        (tester) async {
      await tester.pumpWidget(
        AggApp(
          authRepository: FakeAuthRepository(session: testSession),
          remoteClient: _homeRemoteClient(),
        ),
      );
      await tester.pumpAndSettle();
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.debugShowCheckedModeBanner, isFalse);
      expect(find.byType(CheckedModeBanner), findsNothing);
      expect(find.text('DEBUG'), findsNothing);

      await tester.pumpWidget(
        const AggConfigurationErrorApp(message: 'Falta configuración'),
      );
      await tester.pumpAndSettle();
      final errorApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(errorApp.debugShowCheckedModeBanner, isFalse);
      expect(find.byType(CheckedModeBanner), findsNothing);
      expect(find.text('DEBUG'), findsNothing);
    });
  });
}
