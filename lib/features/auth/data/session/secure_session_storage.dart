import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Puerto del almacenamiento seguro del dispositivo.
///
/// La sesión se guarda con `flutter_secure_storage` (S2); este contrato permite
/// verificar la persistencia con un doble en memoria, sin tocar el keystore.
abstract interface class SecureStoragePort {
  /// Lee el valor guardado bajo [key], o nulo si no existe.
  Future<String?> read(String key);

  /// Guarda [value] bajo [key], reemplazando el anterior.
  Future<void> write(String key, String value);

  /// Borra el valor guardado bajo [key].
  Future<void> delete(String key);
}

/// Implementación de [SecureStoragePort] sobre `flutter_secure_storage`.
class FlutterSecureStorageAdapter implements SecureStoragePort {
  const FlutterSecureStorageAdapter([
    this._storage = const FlutterSecureStorage(),
  ]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Persistencia de la sesión de Supabase en el almacenamiento seguro.
///
/// `supabase_flutter` guarda la sesión —token de acceso y de refresco— en
/// `shared_preferences` con su `SharedPreferencesLocalStorage`, que S2 prohíbe.
/// El SDK permite reemplazar esa implementación, así que se entrega esta en
/// `FlutterAuthClientOptions.localStorage`: la sesión que `Supabase.initialize`
/// restaura al arrancar y la que persiste cada cambio de estado de
/// autenticación queda en `flutter_secure_storage`.
class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage(this._storage);

  /// Clave con la que se guarda la sesión serializada en el almacenamiento
  /// seguro.
  static const String sessionKey = 'agg_supabase_session_v1';

  final SecureStoragePort _storage;

  @override
  Future<void> initialize() async {
    // `flutter_secure_storage` no necesita inicialización explícita.
  }

  @override
  Future<bool> hasAccessToken() async =>
      await _storage.read(sessionKey) != null;

  @override
  Future<String?> accessToken() => _storage.read(sessionKey);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(sessionKey, persistSessionString);

  @override
  Future<void> removePersistedSession() => _storage.delete(sessionKey);
}
