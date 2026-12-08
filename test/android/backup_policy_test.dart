import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Verifica la política de respaldo Android de los movimientos.
///
/// La pantalla de registro promete que «los movimientos se guardan solo en este
/// dispositivo». Android puede copiar los datos de la app a la nube y
/// transferirlos a otro dispositivo, así que la configuración empaquetada debe
/// excluir el almacenamiento de movimientos en todas las versiones:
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

  /// Nombre del archivo de `SharedPreferences` que escribe la app.
  ///
  /// `main.dart` usa `SharedPreferences.getInstance()`, la API heredada, y el
  /// plugin `shared_preferences_android` guarda esos valores en un archivo
  /// cuyo nombre declara él mismo. El test lo resuelve desde el paquete
  /// instalado para que la exclusión apunte al archivo real.
  String movementsPreferencesFile() {
    final packageConfig = jsonDecode(
      readProjectFile('.dart_tool/package_config.json'),
    ) as Map<String, dynamic>;
    final packages = (packageConfig['packages'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final plugin = packages.firstWhere(
      (entry) => entry['name'] == 'shared_preferences_android',
      orElse: () => throw StateError(
        'No se pudo resolver shared_preferences_android desde '
        '.dart_tool/package_config.json.',
      ),
    );
    final root = Uri.parse('${plugin['rootUri']}/');
    final source = File.fromUri(
      root.resolve(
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

  test('la copia en la nube excluye el almacenamiento de movimientos', () {
    final preferencesFile = movementsPreferencesFile();

    final legacy = excludes(readProjectFile(fullBackupRulesPath));
    expect(
      legacy,
      contains('sharedpref:$preferencesFile'),
      reason: 'Android 11 y anteriores copiarían $preferencesFile a la nube.',
    );

    final modern = readProjectFile(dataExtractionRulesPath);
    expect(
      excludes(section(modern, 'cloud-backup')),
      contains('sharedpref:$preferencesFile'),
      reason: 'Android 12 y posteriores copiarían $preferencesFile a la nube.',
    );
  });

  test('la transferencia entre dispositivos excluye los movimientos', () {
    final preferencesFile = movementsPreferencesFile();
    final modern = readProjectFile(dataExtractionRulesPath);

    expect(
      excludes(section(modern, 'device-transfer')),
      contains('sharedpref:$preferencesFile'),
      reason: 'La transferencia directa copiaría $preferencesFile a otro '
          'dispositivo.',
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
