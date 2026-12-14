import 'package:flutter/material.dart';

/// Paleta de la app Android original (ui/theme/Color.kt).
abstract final class AggPalette {
  // Brand greens
  static const Color aggGreen = Color(0xFF1E8E4E);
  static const Color aggGreenDark = Color(0xFF146B3A);
  static const Color aggGreenLight = Color(0xFF9FD8B4);
  static const Color aggGreenContainer = Color(0xFFD6F2E0);
  static const Color aggGreenContainerDark = Color(0xFF0E4A28);

  // Semantic money colors
  static const Color incomeGreen = Color(0xFF2E9E57);
  static const Color expenseRed = Color(0xFFE53935);
  static const Color incomeGreenDarkTheme = Color(0xFF6FD495);
  static const Color expenseRedDarkTheme = Color(0xFFFF8A80);

  // Neutrals
  static const Color neutral10 = Color(0xFF191C1A);
  static const Color neutral95 = Color(0xFFF2F5F2);
  static const Color neutral99 = Color(0xFFFBFDF9);
  static const Color neutral100 = Color(0xFFFFFFFF);
  static const Color neutral98 = Color(0xFFF8FAF8);
  static const Color neutral93 = Color(0xFFECF1ED);
  static const Color neutral90 = Color(0xFFE4EAE5);
  static const Color neutral88 = Color(0xFFDEE5DF);
  static const Color neutral80 = Color(0xFFC6CEC8);
  static const Color neutral40 = Color(0xFF545E56);
  static const Color neutral20 = Color(0xFF2A302B);

  // Dark neutral ramp for container roles
  static const Color neutralDarkLowest = Color(0xFF0B0F0C);
  static const Color neutralDarkLow = Color(0xFF141A15);
  static const Color neutralDark = Color(0xFF191F1A);
  static const Color neutralDarkHigh = Color(0xFF232A24);
  static const Color neutralDarkHighest = Color(0xFF2E352F);
  static const Color neutralDarkVariant = Color(0xFF404942);
  static const Color neutralDarkOnVariant = Color(0xFFBFC9C1);
  static const Color neutralDarkOutline = Color(0xFF89938B);

  // Category palette (icon tints)
  static const Color categoryOrange = Color(0xFFF5A623);
  static const Color categoryBlue = Color(0xFF42A5F5);
  static const Color categoryPurple = Color(0xFF7E57C2);
  static const Color categoryYellow = Color(0xFFFBC02D);
  static const Color categoryPink = Color(0xFFEF5350);
  static const Color categoryTeal = Color(0xFF26A69A);
  static const Color categoryGrey = Color(0xFF90A4AE);
}

/// Colores semánticos que no cubre el [ColorScheme] de Material 3, equivalentes
/// a `AggExtendedColors` en la app original.
@immutable
class AggColors extends ThemeExtension<AggColors> {
  const AggColors({
    required this.income,
    required this.expense,
    this.onCategorySwatch = AggPalette.neutral100,
  });

  const AggColors.light()
      : income = AggPalette.incomeGreen,
        expense = AggPalette.expenseRed,
        onCategorySwatch = AggPalette.neutral100;

  const AggColors.dark()
      : income = AggPalette.incomeGreenDarkTheme,
        expense = AggPalette.expenseRedDarkTheme,
        onCategorySwatch = AggPalette.neutral100;

  final Color income;
  final Color expense;
  final Color onCategorySwatch;

  @override
  AggColors copyWith({
    Color? income,
    Color? expense,
    Color? onCategorySwatch,
  }) {
    return AggColors(
      income: income ?? this.income,
      expense: expense ?? this.expense,
      onCategorySwatch: onCategorySwatch ?? this.onCategorySwatch,
    );
  }

  @override
  AggColors lerp(ThemeExtension<AggColors>? other, double t) {
    if (other is! AggColors) {
      return this;
    }
    return AggColors(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      onCategorySwatch:
          Color.lerp(onCategorySwatch, other.onCategorySwatch, t)!,
    );
  }
}

/// Tema AGG fiel a la app Android original: verde de marca siempre (sin color
/// dinámico), tipografía y superficies neutras para claro y oscuro.
abstract final class AggTheme {
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AggPalette.aggGreen,
    onPrimary: AggPalette.neutral100,
    primaryContainer: AggPalette.aggGreenContainer,
    onPrimaryContainer: AggPalette.aggGreenDark,
    secondary: AggPalette.aggGreenDark,
    onSecondary: AggPalette.neutral100,
    secondaryContainer: AggPalette.aggGreenContainer,
    onSecondaryContainer: AggPalette.aggGreenDark,
    tertiary: AggPalette.categoryBlue,
    onTertiary: AggPalette.neutral100,
    error: AggPalette.expenseRed,
    onError: AggPalette.neutral100,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: AggPalette.neutral99,
    onSurface: AggPalette.neutral10,
    surfaceDim: AggPalette.neutral90,
    surfaceBright: AggPalette.neutral99,
    surfaceContainerLowest: AggPalette.neutral100,
    surfaceContainerLow: AggPalette.neutral98,
    surfaceContainer: AggPalette.neutral95,
    surfaceContainerHigh: AggPalette.neutral93,
    surfaceContainerHighest: AggPalette.neutral90,
    onSurfaceVariant: AggPalette.neutral40,
    // ignore: deprecated_member_use
    surfaceVariant: AggPalette.neutral90,
    outline: AggPalette.neutral80,
    outlineVariant: AggPalette.neutral88,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AggPalette.neutral20,
    onInverseSurface: AggPalette.neutral95,
    inversePrimary: AggPalette.aggGreenLight,
    surfaceTint: AggPalette.aggGreen,
  );

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AggPalette.aggGreenLight,
    onPrimary: AggPalette.aggGreenContainerDark,
    primaryContainer: AggPalette.aggGreenContainerDark,
    onPrimaryContainer: AggPalette.aggGreenContainer,
    secondary: AggPalette.aggGreenLight,
    onSecondary: AggPalette.aggGreenContainerDark,
    secondaryContainer: AggPalette.aggGreenContainerDark,
    onSecondaryContainer: AggPalette.aggGreenContainer,
    tertiary: AggPalette.categoryBlue,
    onTertiary: AggPalette.neutral100,
    error: AggPalette.expenseRedDarkTheme,
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    // La app original deja background/surface en el valor base oscuro de M3.
    surface: Color(0xFF1C1B1F),
    onSurface: Color(0xFFE6E1E5),
    surfaceDim: AggPalette.neutralDarkLowest,
    surfaceBright: AggPalette.neutralDarkHighest,
    surfaceContainerLowest: AggPalette.neutralDarkLowest,
    surfaceContainerLow: AggPalette.neutralDarkLow,
    surfaceContainer: AggPalette.neutralDark,
    surfaceContainerHigh: AggPalette.neutralDarkHigh,
    surfaceContainerHighest: AggPalette.neutralDarkHighest,
    onSurfaceVariant: AggPalette.neutralDarkOnVariant,
    // ignore: deprecated_member_use
    surfaceVariant: AggPalette.neutralDarkVariant,
    outline: AggPalette.neutralDarkOutline,
    outlineVariant: AggPalette.neutralDarkVariant,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AggPalette.neutral95,
    onInverseSurface: AggPalette.neutral20,
    inversePrimary: AggPalette.aggGreen,
    surfaceTint: AggPalette.aggGreenLight,
  );

  static ThemeData light() => _build(
        lightColorScheme,
        const AggColors.light(),
      );

  static ThemeData dark() => _build(
        darkColorScheme,
        const AggColors.dark(),
      );

  static ThemeData themeFor(Brightness brightness) =>
      brightness == Brightness.dark ? dark() : light();

  /// Colores semánticos AGG del tema vigente.
  static AggColors colorsOf(BuildContext context) {
    final colors = Theme.of(context).extension<AggColors>();
    assert(colors != null, 'El ThemeData debe incluir AggColors (AggTheme).');
    return colors ?? const AggColors.light();
  }

  static ThemeData _build(ColorScheme scheme, AggColors colors) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
    );

    final textTheme = base.textTheme.copyWith(
      // Montos grandes (tarjeta de balance, totales de presupuesto).
      displaySmall: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w700,
        fontSize: 34,
        height: 40 / 34,
        letterSpacing: 0,
      ),
      headlineSmall: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
        fontSize: 22,
        height: 28 / 22,
        letterSpacing: 0,
      ),
      titleMedium: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 24 / 16,
        letterSpacing: 0.15,
      ),
      bodyLarge: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 24 / 16,
        letterSpacing: 0.5,
      ),
      labelSmall: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w500,
        fontSize: 11,
        height: 16 / 11,
        letterSpacing: 0.5,
      ),
    );

    final rounded12 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    final rounded14 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final rounded18 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    final buttonText = textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[colors],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: rounded18,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(color: scheme.primary),
        helperStyle: TextStyle(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: rounded14,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outline),
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: rounded14,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: rounded12,
          textStyle: buttonText,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        shape: rounded12,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: rounded18,
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: rounded14,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }
}

/// Acceso corto a los colores semánticos AGG desde un [BuildContext].
extension AggThemeContext on BuildContext {
  AggColors get aggColors => AggTheme.colorsOf(this);
}
