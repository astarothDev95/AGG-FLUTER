import 'dart:convert';
import 'dart:io';

import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:agg/features/auth/domain/entities/auth_session.dart';
import 'package:agg/features/auth/domain/failures/auth_failure.dart';
import 'package:agg/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Respuesta del servicio para un inicio de sesión correcto.
const String _sessionBody = '{"access_token":"access-1",'
    '"token_type":"bearer","expires_in":3600,"refresh_token":"refresh-1",'
    '"user":{"id":"u1","app_metadata":{},"user_metadata":{},'
    '"aud":"authenticated","created_at":"2024-03-15T10:00:00Z",'
    '"email":"ana@example.com"}}';

/// Cliente Supabase real sobre un transporte falso: ninguna prueba usa la red.
SupabaseClient _buildClient(MockClient transport) => SupabaseClient(
      'https://proyecto.supabase.co',
      'clave-publicable',
      httpClient: transport,
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: _InMemoryAsyncStorage(),
      ),
    );

/// Doble en memoria del almacenamiento del verificador PKCE del SDK.
class _InMemoryAsyncStorage extends GotrueAsyncStorage {
  const _InMemoryAsyncStorage();

  static final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _values[key];

  @override
  Future<void> setItem({required String key, required String value}) async {
    _values[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    _values.remove(key);
  }
}

/// JWT mínimo con el `exp` indicado: el SDK lee el vencimiento de ahí.
String _jwtWithExpiration(int exp) {
  final header = base64Url.encode(utf8.encode('{"alg":"none","typ":"JWT"}'));
  final payload = base64Url.encode(utf8.encode('{"exp":$exp,"sub":"u1"}'));
  return '$header.$payload.firma';
}

String _sessionPayload({
  required String accessToken,
  required String? refreshToken,
  Map<String, Object?> userMetadata = const <String, Object?>{},
}) =>
    jsonEncode(<String, Object?>{
      'access_token': accessToken,
      'token_type': 'bearer',
      'expires_in': 3600,
      'refresh_token': refreshToken,
      'user': <String, Object?>{
        'id': 'u1',
        'app_metadata': <String, Object?>{},
        'user_metadata': userMetadata,
        'aud': 'authenticated',
        'created_at': '2024-03-15T10:00:00Z',
        'email': 'ana@example.com',
      },
    });

String _expiredStoredSession({String? refreshToken = 'refresh-vencido'}) =>
    _sessionPayload(
      accessToken: _jwtWithExpiration(
        DateTime.now()
                .subtract(const Duration(hours: 1))
                .millisecondsSinceEpoch ~/
            1000,
      ),
      refreshToken: refreshToken,
    );

String _validRefreshedSession() => _sessionPayload(
      accessToken: _jwtWithExpiration(
        DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
            1000,
      ),
      refreshToken: 'refresh-nuevo',
    );

http.Response _jsonResponse(
  String body,
  int statusCode, {
  required http.Request request,
}) =>
    http.Response(
      body,
      statusCode,
      request: request,
      headers: <String, String>{
        'content-type': 'application/json',
        // El servicio real informa la versión de su API y el SDK la usa para
        // leer el código de error (`code` en lugar de `error_code`).
        'x-supabase-api-version': '2024-01-01',
      },
    );

void main() {
  test('inicia sesión en el servicio y devuelve la sesión', () async {
    http.Request? sent;
    final client = _buildClient(MockClient((request) async {
      sent = request;
      return _jsonResponse(_sessionBody, 200, request: request);
    }));
    final AuthRepository repository = SupabaseAuthRepository(client);

    final session = await repository.signIn(
      email: 'ana@example.com',
      password: 'secreta',
    );

    expect(session, const AuthSession(userId: 'u1', email: 'ana@example.com'));
    expect(session.displayName, 'Usuario');
    expect(sent?.url.path, '/auth/v1/token');
    expect(sent?.url.queryParameters['grant_type'], 'password');
    expect(
      (jsonDecode(sent!.body) as Map<String, Object?>)['email'],
      'ana@example.com',
    );
    expect(await repository.currentSession(), session);
  });

  test('sin sesión guardada la sesión actual es nula', () async {
    final client = _buildClient(
      MockClient((request) async =>
          _jsonResponse('{}', 200, request: request)),
    );
    final AuthRepository repository = SupabaseAuthRepository(client);

    expect(await repository.currentSession(), isNull);
  });

  test('traduce el rechazo de credenciales a un mensaje en español', () async {
    final client = _buildClient(
      MockClient(
        (request) async => _jsonResponse(
          '{"code":"invalid_credentials","message":"Invalid login credentials"}',
          400,
          request: request,
        ),
      ),
    );
    final AuthRepository repository = SupabaseAuthRepository(client);

    await expectLater(
      repository.signIn(email: 'ana@example.com', password: 'mala'),
      throwsA(
        isA<AuthFailure>()
            .having(
              (failure) => failure.message,
              'message',
              'El correo o la contraseña son incorrectos.',
            )
            .having((failure) => failure.canRetry, 'canRetry', isFalse),
      ),
    );
  });

  test('traduce el correo ya registrado al registrar la cuenta', () async {
    final client = _buildClient(
      MockClient(
        (request) async => _jsonResponse(
          '{"code":"user_already_exists","message":"User already registered"}',
          422,
          request: request,
        ),
      ),
    );
    final AuthRepository repository = SupabaseAuthRepository(client);

    await expectLater(
      repository.signUp(
        email: 'ana@example.com',
        password: 'secreta',
        name: 'Danny',
      ),
      throwsA(
        isA<AuthFailure>().having(
          (failure) => failure.message,
          'message',
          'Ese correo ya está registrado.',
        ),
      ),
    );
  });

  test('el registro guarda el nombre recortado en los metadatos', () async {
    http.Request? sent;
    final client = _buildClient(MockClient((request) async {
      sent = request;
      return _jsonResponse(
        '{"id":"u1","email":"ana@example.com","aud":"authenticated",'
        '"created_at":"2024-03-15T10:00:00Z","app_metadata":{},'
        '"user_metadata":{"display_name":"Danny"}}',
        200,
        request: request,
      );
    }));
    final AuthRepository repository = SupabaseAuthRepository(client);

    await repository.signUp(
      email: 'ana@example.com',
      password: 'secreta',
      name: '  Danny  ',
    );

    expect(sent?.url.path, '/auth/v1/signup');
    final body = jsonDecode(sent!.body) as Map<String, Object?>;
    expect(body['data'], <String, Object?>{'display_name': 'Danny'});
  });

  test('expone el nombre de los metadatos al iniciar sesión', () async {
    final client = _buildClient(
      MockClient(
        (request) async => _jsonResponse(
          _sessionBody.replaceFirst(
            '"user_metadata":{}',
            '"user_metadata":{"display_name":"Danny"}',
          ),
          200,
          request: request,
        ),
      ),
    );
    final AuthRepository repository = SupabaseAuthRepository(client);

    final session = await repository.signIn(
      email: 'ana@example.com',
      password: 'secreta',
    );

    expect(session.displayName, 'Danny');
  });

  test('usa Usuario si el nombre en los metadatos está en blanco', () async {
    final client = _buildClient(
      MockClient(
        (request) async => _jsonResponse(
          _sessionBody.replaceFirst(
            '"user_metadata":{}',
            '"user_metadata":{"display_name":"   "}',
          ),
          200,
          request: request,
        ),
      ),
    );
    final AuthRepository repository = SupabaseAuthRepository(client);

    final session = await repository.signIn(
      email: 'ana@example.com',
      password: 'secreta',
    );

    expect(session.displayName, 'Usuario');
  });

  test('un fallo de red al iniciar sesión es reintentable', () async {
    final client = _buildClient(
      MockClient((request) async => throw const SocketException('sin red')),
    );
    final AuthRepository repository = SupabaseAuthRepository(client);

    await expectLater(
      repository.signIn(email: 'ana@example.com', password: 'secreta'),
      throwsA(
        isA<AuthFailure>()
            .having(
              (failure) => failure.message,
              'message',
              RemoteFailure.unreachableMessage,
            )
            .having((failure) => failure.canRetry, 'canRetry', isTrue),
      ),
    );
  });

  test('el registro sin sesión pide confirmar el correo', () async {
    final client = _buildClient(
      MockClient(
        (request) async => _jsonResponse(
          '{"id":"u1","email":"ana@example.com","aud":"authenticated",'
          '"created_at":"2024-03-15T10:00:00Z","app_metadata":{},'
          '"user_metadata":{}}',
          200,
          request: request,
        ),
      ),
    );
    final AuthRepository repository = SupabaseAuthRepository(client);

    final session = await repository.signUp(
      email: 'ana@example.com',
      password: 'secreta',
      name: 'Danny',
    );

    expect(session, isNull);
    expect(await repository.currentSession(), isNull);
  });

  test('avisa la sesión iniciada y su descarte por el servicio', () async {
    final client = _buildClient(MockClient((request) async {
      if (request.url.path == '/auth/v1/logout') {
        return http.Response('', 204, request: request);
      }
      return _jsonResponse(_sessionBody, 200, request: request);
    }));
    final AuthRepository repository = SupabaseAuthRepository(client);
    final events = <AuthSession?>[];
    final subscription = repository.sessionChanges.listen(events.add);

    await repository.signIn(email: 'ana@example.com', password: 'secreta');
    await repository.signOut();
    await subscription.cancel();

    expect(events, <AuthSession?>[
      const AuthSession(userId: 'u1', email: 'ana@example.com'),
      null,
    ]);
  });

  test('cierra la sesión en el servicio y la descarta localmente', () async {
    final paths = <String>[];
    final client = _buildClient(MockClient((request) async {
      paths.add(request.url.path);
      if (request.url.path == '/auth/v1/logout') {
        return http.Response('', 204, request: request);
      }
      return _jsonResponse(_sessionBody, 200, request: request);
    }));
    final AuthRepository repository = SupabaseAuthRepository(client);
    await repository.signIn(email: 'ana@example.com', password: 'secreta');

    await repository.signOut();

    expect(paths, <String>['/auth/v1/token', '/auth/v1/logout']);
    expect(await repository.currentSession(), isNull);
  });

  test('la sesión restaurada expone el nombre de los metadatos', () async {
    final client = _buildClient(
      MockClient((request) async => _jsonResponse('{}', 500, request: request)),
    );
    await client.auth.setInitialSession(
      _sessionPayload(
        accessToken: _jwtWithExpiration(
          DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
              1000,
        ),
        refreshToken: 'refresh-1',
        userMetadata: <String, Object?>{'display_name': 'Danny'},
      ),
    );
    final AuthRepository repository = SupabaseAuthRepository(client);

    final session = await repository.currentSession();

    expect(session?.displayName, 'Danny');
  });

  test('renueva una sesión guardada vencida antes de considerarla vigente',
      () async {
    http.Request? refreshRequest;
    final client = _buildClient(MockClient((request) async {
      if (request.url.path == '/auth/v1/token' &&
          request.url.queryParameters['grant_type'] == 'refresh_token') {
        refreshRequest = request;
        return _jsonResponse(
          _validRefreshedSession(),
          200,
          request: request,
        );
      }
      return _jsonResponse('{}', 500, request: request);
    }));
    await client.auth.setInitialSession(_expiredStoredSession());
    expect(client.auth.currentSession?.isExpired, isTrue);
    final AuthRepository repository = SupabaseAuthRepository(client);

    final session = await repository.currentSession();

    expect(session, const AuthSession(userId: 'u1', email: 'ana@example.com'));
    expect(refreshRequest, isNotNull);
    expect(
      (jsonDecode(refreshRequest!.body) as Map<String, Object?>)[
          'refresh_token'],
      'refresh-vencido',
    );
    expect(client.auth.currentSession?.isExpired, isFalse);
  });

  test('si el refresco de la sesión vencida es rechazado no hay sesión',
      () async {
    var refreshCalls = 0;
    final client = _buildClient(MockClient((request) async {
      if (request.url.path == '/auth/v1/token' &&
          request.url.queryParameters['grant_type'] == 'refresh_token') {
        refreshCalls++;
        return _jsonResponse(
          '{"code":"invalid_grant","message":"Invalid Refresh Token"}',
          400,
          request: request,
        );
      }
      return _jsonResponse('{}', 500, request: request);
    }));
    await client.auth.setInitialSession(_expiredStoredSession());
    final AuthRepository repository = SupabaseAuthRepository(client);

    expect(await repository.currentSession(), isNull);
    expect(refreshCalls, 1);
  });

  test('una sesión vencida sin token de refresco no se considera vigente',
      () async {
    final client = _buildClient(
      MockClient((request) async => _jsonResponse('{}', 500, request: request)),
    );
    await client.auth.setInitialSession(
      _expiredStoredSession(refreshToken: null),
    );
    expect(client.auth.currentSession?.isExpired, isTrue);
    final AuthRepository repository = SupabaseAuthRepository(client);

    expect(await repository.currentSession(), isNull);
  });
}
