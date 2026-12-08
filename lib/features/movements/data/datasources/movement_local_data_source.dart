import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/movement_model.dart';

/// Guarda los movimientos en el almacenamiento local del dispositivo.
class MovementLocalDataSource {
  MovementLocalDataSource(this._preferences);

  static const String storageKey = 'agg_movements_v1';

  /// Mensaje usado cuando el contenido guardado no se puede interpretar.
  static const String corruptedMessage =
      'No se pudieron leer los movimientos guardados.';

  final SharedPreferences _preferences;

  List<MovementModel> read() {
    final raw = _preferences.getString(storageKey);
    if (raw == null) {
      return const <MovementModel>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException(corruptedMessage);
      }
      return decoded
          .map((item) => MovementModel.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } on FormatException {
      throw const FormatException(corruptedMessage);
    } on TypeError {
      throw const FormatException(corruptedMessage);
    }
  }

  Future<void> write(List<MovementModel> movements) async {
    final encoded = jsonEncode(
      movements.map((movement) => movement.toJson()).toList(growable: false),
    );
    final stored = await _preferences.setString(storageKey, encoded);
    if (!stored) {
      throw StateError('No se pudo guardar el movimiento en el dispositivo.');
    }
  }
}
