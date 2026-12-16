import 'dart:async';
import 'dart:convert';

import 'package:agg/app.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:agg/features/auth/domain/entities/auth_session.dart';
import 'package:agg/features/auth/domain/failures/auth_failure.dart';
import 'package:agg/features/auth/domain/repositories/auth_repository.dart';
import 'package:agg/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../home/doubles/home_doubles.dart';
import '../doubles/auth_doubles.dart';

const Key _retryButton = Key('auth_retry_button');

/// Repositorio real de auth sobre un SDK falso: ninguna prueba usa la red.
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
        'x-supabase-api-version': '2024-01-01',
      },
    );

/// JWT mínimo con el `exp` indicado: el SDK lee el vencimiento de ahí.
String _jwtWithExpiration(int exp) {
  final header = base64Url.encode(utf8.encode('{"alg":"none","typ":"JWT"}'));
  final payload = base64Url.encode(utf8.encode('{"exp":$exp,"sub":"u1"}'));
  return '$header.$payload.firma';
}

String _sessionBody({
  required String accessToken,
  required String refreshToken,
}) =>
    jsonEncode(<String, Object?>{
      'access_token': accessToken,
      'token_type': 'bearer',
      'expires_in': 3600,
      'refresh_token': refreshToken,
      'user': <String, Object?>{
        'id': 'u1',
        'app_metadata': <String, Object?>{},
        'user_metadata': <String, Object?>{},
        'aud': 'authenticated',
        'created_at': '2024-03-15T10:00:00Z',
        'email': 'ana@example.com',
      },
    });

String _expiredStoredSession() {
  final expiredAt =
      DateTime.now().subtract(const Duration(hours: 1)).millisecondsSinceEpoch ~/
          1000;
  return _sessionBody(
    accessToken: _jwtWithExpiration(expiredAt),
    refreshToken: 'refresh-vencido',
  );
}

String _validRefreshedSession() {
  final expiresAt =
      DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
          1000;
  return _sessionBody(
    accessToken: _jwtWithExpiration(expiresAt),
    refreshToken: 'refresh-nuevo',
  );
}

/// Repositorio cuya restauración queda pendiente hasta que la prueba la resuelve.
class _PendingRestoreAuthRepository extends FakeAuthRepository {
  final Completer<AuthSession?> restoreCompleter =
      Completer<AuthSession?>();

  @override
  Future<AuthSession?> currentSession() {
    currentSessionCalls++;
    return restoreCompleter.future;
  }
}

Future<void> _pumpApp(WidgetTester tester, AuthRepository auth) async {
  await tester.pumpWidget(
    AggApp(
      authRepository: auth,
      remoteClient: FakeRemoteClient(),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets(
      'una ruta protegida espera la restauración y vuelve al destino pedido',
      (tester) async {
    final auth = _PendingRestoreAuthRepository();
    await _pumpApp(tester, auth);

    // Mientras restaura no se muestra ni la pantalla protegida ni el login.
    expect(find.text('Restaurando sesión…'), findsOneWidget);
    expect(find.byType(SignInPage), findsNothing);
    expect(find.text('Inicio'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);

    // El usuario pide una ruta protegida mientras la restauración sigue pendiente.
    GoRouter.of(tester.element(find.byType(Scaffold))).go('/movimientos');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Restaurando sesión…'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);
    expect(find.text('Todavía no hay transacciones.'), findsNothing);

    // La sesión guardada resulta válida: se muestra el destino pedido.
    auth.restoreCompleter.complete(testSession);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
    expect(find.text('Restaurando sesión…'), findsNothing);
    expect(find.byType(SignInPage), findsNothing);
  });

  testWidgets(
      'si la restauración no encuentra sesión lleva al inicio de sesión',
      (tester) async {
    final auth = _PendingRestoreAuthRepository();
    await _pumpApp(tester, auth);

    GoRouter.of(tester.element(find.byType(Scaffold))).go('/movimientos');
    await tester.pump();

    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);

    auth.restoreCompleter.complete(null);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);
  });

  testWidgets(
      'una sesión guardada vencida no abre la pantalla protegida hasta '
      'confirmar el refresco', (tester) async {
    final refreshResponse = Completer<http.Response>();
    late http.Request refreshRequest;
    var refreshCalls = 0;
    final client = _buildClient(MockClient((request) async {
      if (request.url.path == '/auth/v1/token' &&
          request.url.queryParameters['grant_type'] == 'refresh_token') {
        refreshCalls++;
        refreshRequest = request;
        return refreshResponse.future;
      }
      return _jsonResponse('{}', 500, request: request);
    }));
    await client.auth.setInitialSession(_expiredStoredSession());
    expect(client.auth.currentSession?.isExpired, isTrue);

    await _pumpApp(tester, SupabaseAuthRepository(client));

    expect(find.text('Restaurando sesión…'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);
    expect(refreshCalls, 1);

    GoRouter.of(tester.element(find.byType(Scaffold))).go('/movimientos');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Restaurando sesión…'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);
    expect(find.text('Todavía no hay transacciones.'), findsNothing);

    refreshResponse.complete(
      _jsonResponse(
        _validRefreshedSession(),
        200,
        request: refreshRequest,
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(refreshCalls, 1);
    expect(find.widgetWithText(AppBar, 'Historial'), findsOneWidget);
    expect(find.text('Restaurando sesión…'), findsNothing);
    expect(client.auth.currentSession?.isExpired, isFalse);
  });

  testWidgets(
      'una sesión guardada vencida con refresco rechazado vuelve a iniciar '
      'sesión', (tester) async {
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
    expect(client.auth.currentSession?.isExpired, isTrue);

    await _pumpApp(tester, SupabaseAuthRepository(client));
    await tester.pumpAndSettle();

    expect(refreshCalls, 1);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);
  });

  testWidgets(
      'un fallo de red al restaurar la sesión espera, ofrece reintentar y '
      'conserva las credenciales guardadas', (tester) async {
    final auth = FakeAuthRepository(session: testSession)
      ..currentSessionError = const AuthFailure(
        RemoteFailure.unreachableMessage,
        canRetry: true,
      );

    await _pumpApp(tester, auth);
    await tester.pumpAndSettle();

    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Historial'), findsNothing);
    expect(find.text(RemoteFailure.unreachableMessage), findsOneWidget);
    expect(find.byKey(_retryButton), findsOneWidget);
    expect(auth.session, testSession);

    await tester.tap(find.byKey(_retryButton));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsOneWidget);
    expect(auth.currentSessionCalls, 2);
    expect(auth.session, testSession);
  });
}
