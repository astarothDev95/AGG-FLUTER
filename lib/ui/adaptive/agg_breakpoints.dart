import 'package:flutter/widgets.dart';

/// Clases de ancho de ventana usadas por la app original (S18).
enum AggWindowSize { compact, wide }

/// Umbral de la app original: Material 3 Compact es < 600 dp y Medium o
/// Expanded es >= 600 dp (`AggApp.kt:60`).
abstract final class AggBreakpoints {
  /// Ancho mínimo (dp) de la ventana ancha (Medium/Expanded).
  static const double wideMinWidth = 600;

  /// Clase de ancho para [width] en píxeles lógicos.
  static AggWindowSize forWidth(double width) =>
      width >= wideMinWidth ? AggWindowSize.wide : AggWindowSize.compact;

  /// `true` cuando [width] corresponde al diseño ancho con riel (S18).
  static bool isWide(double width) => forWidth(width) == AggWindowSize.wide;
}

/// Expone la clase de ancho derivada de [MediaQuery] y se reconstruye cuando
/// cambia el tamaño de la ventana (rotación o redimensionado).
class AggAdaptiveBuilder extends StatelessWidget {
  const AggAdaptiveBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, AggWindowSize size) builder;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return builder(context, AggBreakpoints.forWidth(width));
  }
}
