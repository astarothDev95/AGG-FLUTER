/// URL y clave publicable del proyecto Supabase, fuera del repositorio (S6).
///
/// Ningún valor se escribe en el código: la compilación los entrega con
/// `--dart-define` y [fromEnvironment] los lee. Si falta alguno, la app no puede
/// conectarse y lo informa con [MissingSupabaseConfigurationException] en lugar
/// de arrancar a medias.
class SupabaseConfig {
  const SupabaseConfig._({required this.url, required this.publishableKey});

  /// Nombre del `--dart-define` con la URL del proyecto.
  static const String urlDefine = 'SUPABASE_URL';

  /// Nombre del `--dart-define` con la clave publicable (anon) del proyecto.
  static const String publishableKeyDefine = 'SUPABASE_PUBLISHABLE_KEY';

  /// URL del proyecto, por ejemplo `https://<proyecto>.supabase.co`.
  final String url;

  /// Clave publicable del proyecto; no es un secreto de servidor.
  final String publishableKey;

  /// Lee la configuración de los `--dart-define` de la compilación.
  factory SupabaseConfig.fromEnvironment() => SupabaseConfig(
        url: const String.fromEnvironment(urlDefine),
        publishableKey: const String.fromEnvironment(publishableKeyDefine),
      );

  /// Valida la configuración recibida y descarta los espacios sobrantes.
  factory SupabaseConfig({
    required String url,
    required String publishableKey,
  }) {
    final trimmedUrl = url.trim();
    final trimmedKey = publishableKey.trim();
    final missing = <String>[
      if (trimmedUrl.isEmpty) urlDefine,
      if (trimmedKey.isEmpty) publishableKeyDefine,
    ];
    if (missing.isNotEmpty) {
      throw MissingSupabaseConfigurationException(missing);
    }
    return SupabaseConfig._(url: trimmedUrl, publishableKey: trimmedKey);
  }
}

/// La compilación no define la configuración de Supabase (S6).
class MissingSupabaseConfigurationException implements Exception {
  const MissingSupabaseConfigurationException(this.missingDefines);

  /// Nombres de los `--dart-define` que no llegaron a la compilación.
  final List<String> missingDefines;

  /// Texto que la app muestra al usuario.
  String get message {
    final defines =
        missingDefines.map((name) => '--dart-define=$name').join(' y ');
    return 'Falta la configuración de Supabase: compilá la app con $defines.';
  }

  @override
  String toString() => message;
}
