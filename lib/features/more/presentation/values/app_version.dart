/// Versión visible de la app, única constante documentada (S11).
///
/// Debe coincidir con `version:` de `pubspec.yaml` (`1.0.0+1`): se mantiene acá
/// para mostrar «Versión 1.0.0» en «Acerca de AGG» sin agregar un paquete.
abstract final class AppVersion {
  static const String current = '1.0.0';
}
