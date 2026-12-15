import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'core/remote/supabase_remote_client.dart';
import 'features/auth/data/repositories/supabase_auth_repository.dart';
import 'features/auth/data/session/secure_session_storage.dart';
import 'features/movements/data/datasources/movement_local_data_source.dart';
import 'features/movements/data/repositories/local_movement_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // La URL y la clave publicable llegan por --dart-define: no se escriben en el
  // repositorio. Sin ellas la app no puede autenticar ni consultar datos.
  final SupabaseConfig config;
  try {
    config = SupabaseConfig.fromEnvironment();
  } on MissingSupabaseConfigurationException catch (error) {
    runApp(AggConfigurationErrorApp(message: error.message));
    return;
  }

  final supabase = await Supabase.initialize(
    url: config.url,
    publishableKey: config.publishableKey,
    authOptions: FlutterAuthClientOptions(
      // La sesión (token de acceso y de refresco) se guarda en el
      // almacenamiento seguro, no en shared_preferences (S2).
      localStorage: SecureSessionStorage(const FlutterSecureStorageAdapter()),
    ),
  );

  final preferences = await SharedPreferences.getInstance();
  runApp(
    AggApp(
      movementRepository: LocalMovementRepository(
        MovementLocalDataSource(preferences),
      ),
      authRepository: SupabaseAuthRepository(supabase.client),
      remoteClient: SupabaseRemoteClient(supabase.client),
    ),
  );
}
