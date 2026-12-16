import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Verifica la política de respaldo Android de los archivos de autenticación.
///
/// Los datos de negocio ya no viven en el dispositivo (S13), pero la app sí
/// guarda estado de autenticación en dos archivos de `SharedPreferences`:
///
/// * `FlutterSharedPreferences.xml`: lo usa `supabase_flutter` para guardar su
///   verificador PKCE.
/// * El archivo de `flutter_secure_storage` (`FlutterSecureStorage.xml` por
///   defecto): guarda el token de sesión de Supabase.
///
/// Android puede copiar los datos de la app a la nube y transferirlos a otro
/// dispositivo, así que la configuración empaquetada debe excluir ambos
/// archivos en todas las versiones:
///
/// * Android 11 (API 30) y anteriores: `android:fullBackupContent`.
/// * Android 12 (API 31) y posteriores: `android:dataExtractionRules`, con
///   secciones separadas de copia en la nube y de transferencia entre
///   dispositivos.
///
/// Las pruebas leen los archivos reales del proyecto Android; no hay copia
/// duplicada de la configuración en el test.
void main() {
  const manifestPath = 'android/app/src/main/AndroidManifest.xml';
  const fullBackupRulesPath = 'android/app/src/main/res/xml/backup_rules.xml';
  const dataExtractionRulesPath =
      'android/app/src/main/res/xml/data_extraction_rules.xml';

  String readProjectFile(String path) {
    final file = File(path);
    expect(
      file.existsSync(),
      isTrue,
      reason: 'Falta el archivo $path, requerido por la política de respaldo.',
    );
    return file.readAsStringSync();
  }

  /// Devuelve el valor del atributo `android:<name>` de la etiqueta XML dada.
  String? attributeValue(String tag, String name) {
    final match = RegExp('android:$name\\s*=\\s*"([^"]*)"').firstMatch(tag);
    return match?.group(1);
  }

  /// Devuelve los elementos `<exclude .../>` de un fragmento XML como
  /// descripciones `domain:path`.
  List<String> excludes(String xml) {
    return RegExp(r'<exclude\b[^>]*/?>')
        .allMatches(xml)
        .map((match) {
          final tag = match.group(0)!;
          final domain = RegExp(r'domain\s*=\s*"([^"]*)"').firstMatch(tag);
          final path = RegExp(r'path\s*=\s*"([^"]*)"').firstMatch(tag);
          return '${domain?.group(1)}:${path?.group(1)}';
        })
        .toList(growable: false);
  }

  String section(String xml, String tag) {
    final match =
        RegExp('<$tag>([\\s\\S]*?)</$tag>').firstMatch(xml);
    expect(
      match,
      isNotNull,
      reason: 'La regla de datos no declara la sección <$tag>.',
    );
    return match!.group(1)!;
  }

  /// Raíz del paquete resuelto desde `.dart_tool/package_config.json`.
  Uri packageRoot(String name) {
    final packageConfig = jsonDecode(
      readProjectFile('.dart_tool/package_config.json'),
    ) as Map<String, dynamic>;
    final packages = (packageConfig['packages'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final plugin = packages.firstWhere(
      (entry) => entry['name'] == name,
      orElse: () => throw StateError(
        'No se pudo resolver $name desde .dart_tool/package_config.json.',
      ),
    );
    return Uri.parse('${plugin['rootUri']}/');
  }

  /// Nombre del archivo de `SharedPreferences` que usa `supabase_flutter`
  /// para su verificador PKCE.
  ///
  /// El plugin `shared_preferences_android` declara el nombre del archivo; el
  /// test lo resuelve desde el paquete instalado para que la exclusión apunte
  /// al archivo real.
  String supabasePreferencesFile() {
    final source = File.fromUri(
      packageRoot('shared_preferences_android').resolve(
        'android/src/main/kotlin/io/flutter/plugins/sharedpreferences/'
        'SharedPreferencesPlugin.kt',
      ),
    ).readAsStringSync();
    final name = RegExp(r'const val SHARED_PREFERENCES_NAME\s*=\s*"([^"]+)"')
        .firstMatch(source)
        ?.group(1);
    expect(
      name,
      isNotNull,
      reason: 'shared_preferences_android ya no declara '
          'SHARED_PREFERENCES_NAME; revisar la política de respaldo.',
    );
    return '$name.xml';
  }

  /// Nombre del archivo de `SharedPreferences` que usa `flutter_secure_storage`
  /// para el token de sesión.
  String secureStoragePreferencesFile() {
    final source = File.fromUri(
      packageRoot('flutter_secure_storage').resolve(
        'android/src/main/java/com/it_nomads/fluttersecurestorage/'
        'FlutterSecureStorageConfig.java',
      ),
    ).readAsStringSync();
    final name = RegExp(r'DEFAULT_PREF_NAME\s*=\s*"([^"]+)"')
        .firstMatch(source)
        ?.group(1);
    expect(
      name,
      isNotNull,
      reason: 'flutter_secure_storage ya no declara DEFAULT_PREF_NAME; '
          'revisar la política de respaldo.',
    );
    return '$name.xml';
  }

  test('el manifiesto declara las reglas de respaldo de cada versión', () {
    final manifest = readProjectFile(manifestPath);
    final application =
        RegExp(r'<application\b[\s\S]*?>').firstMatch(manifest)?.group(0);
    expect(application, isNotNull, reason: 'El manifiesto no declara <application>.');

    expect(
      attributeValue(application!, 'fullBackupContent'),
      '@xml/backup_rules',
      reason: 'Android 11 y anteriores necesitan android:fullBackupContent.',
    );
    expect(
      attributeValue(application, 'dataExtractionRules'),
      '@xml/data_extraction_rules',
      reason: 'Android 12 y posteriores necesitan '
          'android:dataExtractionRules, que reemplaza a fullBackupContent.',
    );
  });

  test('la copia en la nube excluye el verificador PKCE y el token de sesión',
      () {
    final pkceFile = supabasePreferencesFile();
    final sessionFile = secureStoragePreferencesFile();

    final legacy = excludes(readProjectFile(fullBackupRulesPath));
    expect(
      legacy,
      contains('sharedpref:$pkceFile'),
      reason: 'Android 11 y anteriores copiarían $pkceFile (verificador PKCE) '
          'a la nube.',
    );
    expect(
      legacy,
      contains('sharedpref:$sessionFile'),
      reason: 'Android 11 y anteriores copiarían $sessionFile (token de sesión) '
          'a la nube.',
    );

    final modern = readProjectFile(dataExtractionRulesPath);
    final cloudBackup = excludes(section(modern, 'cloud-backup'));
    expect(
      cloudBackup,
      contains('sharedpref:$pkceFile'),
      reason: 'Android 12 y posteriores copiarían $pkceFile (verificador PKCE) '
          'a la nube.',
    );
    expect(
      cloudBackup,
      contains('sharedpref:$sessionFile'),
      reason: 'Android 12 y posteriores copiarían $sessionFile (token de '
          'sesión) a la nube.',
    );
  });

  test('la transferencia entre dispositivos excluye el verificador PKCE y el '
      'token de sesión', () {
    final pkceFile = supabasePreferencesFile();
    final sessionFile = secureStoragePreferencesFile();
    final modern = readProjectFile(dataExtractionRulesPath);
    final transfer = excludes(section(modern, 'device-transfer'));

    expect(
      transfer,
      contains('sharedpref:$pkceFile'),
      reason: 'La transferencia directa copiaría $pkceFile (verificador PKCE) '
          'a otro dispositivo.',
    );
    expect(
      transfer,
      contains('sharedpref:$sessionFile'),
      reason: 'La transferencia directa copiaría $sessionFile (token de sesión) '
          'a otro dispositivo.',
    );
  });

  test('el manifiesto conserva la actividad de inicio y el embedding Flutter',
      () {
    final manifest = readProjectFile(manifestPath);
    final activity = RegExp(r'<activity\b[\s\S]*?</activity>').firstMatch(manifest)
        ?.group(0);
    expect(activity, isNotNull, reason: 'El manifiesto ya no declara actividad.');

    expect(attributeValue(activity!, 'name'), '.MainActivity');
    expect(attributeValue(activity, 'exported'), 'true');
    expect(activity, contains('android.intent.category.LAUNCHER'));
    expect(
      manifest,
      contains('android:name="flutterEmbedding"'),
      reason: 'Flutter necesita los metadatos de embedding que ya existían.',
    );
  });
}
