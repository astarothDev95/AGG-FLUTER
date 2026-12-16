import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

/// Los tests heredados del shell describen el diseño compacto de teléfono
/// (S12); su viewport por defecto es 360x780 dp. El diseño ancho del riel se
/// prueba explícitamente fijando 780x360, 1024x768 y 1280x800 (S18).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final view = binding.platformDispatcher.implicitView!;
  view.physicalSize = const Size(360, 780);
  view.devicePixelRatio = 1.0;
  await testMain();
}
