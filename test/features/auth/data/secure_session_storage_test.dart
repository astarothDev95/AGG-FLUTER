import 'package:agg/features/auth/data/session/secure_session_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble en memoria del puerto de almacenamiento seguro: no toca el dispositivo.
class _InMemorySecureStorage implements SecureStoragePort {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

const String _persistedSession = '{"access_token":"access-1",'
    '"refresh_token":"refresh-1","token_type":"bearer"}';

void main() {
  test('sin sesión guardada no hay token que restaurar', () async {
    final storage = SecureSessionStorage(_InMemorySecureStorage());
    await storage.initialize();

    expect(await storage.hasAccessToken(), isFalse);
    expect(await storage.accessToken(), isNull);
  });

  test('guarda la sesión en el almacenamiento seguro y la restaura al reabrir',
      () async {
    final device = _InMemorySecureStorage();
    await SecureSessionStorage(device).persistSession(_persistedSession);

    // La sesión queda en el almacenamiento seguro, bajo la clave propia.
    expect(device.values, <String, String>{
      SecureSessionStorage.sessionKey: _persistedSession,
    });

    // Una instancia nueva (la app reabierta) la lee de vuelta.
    final restored = SecureSessionStorage(device);
    await restored.initialize();

    expect(await restored.hasAccessToken(), isTrue);
    expect(await restored.accessToken(), _persistedSession);
  });

  test('cerrar sesión borra la sesión guardada', () async {
    final device = _InMemorySecureStorage();
    final storage = SecureSessionStorage(device);
    await storage.persistSession(_persistedSession);

    await storage.removePersistedSession();

    expect(device.values, isEmpty);
    expect(await storage.hasAccessToken(), isFalse);
    expect(await storage.accessToken(), isNull);
  });
}
