import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Verifica que la etiqueta del lanzador bajo el icono de la app coincida con
/// la de la app original (`app_name` = «AGG»), no con el nombre en minúsculas.
///
/// La prueba lee el manifiesto real del proyecto Android; no hay copia
/// duplicada de la configuración en el test.
void main() {
  const manifestPath = 'android/app/src/main/AndroidManifest.xml';

  String readProjectFile(String path) {
    final file = File(path);
    expect(
      file.existsSync(),
      isTrue,
      reason: 'Falta el archivo $path, requerido por la etiqueta del lanzador.',
    );
    return file.readAsStringSync();
  }

  /// Devuelve el valor del atributo `android:<name>` de la etiqueta XML dada.
  String? attributeValue(String tag, String name) {
    final match = RegExp('android:$name\\s*=\\s*"([^"]*)"').firstMatch(tag);
    return match?.group(1);
  }

  test('el manifiesto declara la etiqueta del lanzador «AGG»', () {
    final manifest = readProjectFile(manifestPath);
    final application =
        RegExp(r'<application\b[\s\S]*?>').firstMatch(manifest)?.group(0);
    expect(
      application,
      isNotNull,
      reason: 'El manifiesto no declara <application>.',
    );

    expect(
      attributeValue(application!, 'label'),
      'AGG',
      reason: 'La etiqueta del lanzador debe ser «AGG», como en la app '
          'original.',
    );
  });
}
