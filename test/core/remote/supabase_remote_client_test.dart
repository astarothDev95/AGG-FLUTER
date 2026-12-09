import 'dart:convert';
import 'dart:io';

import 'package:agg/core/remote/remote_client.dart';
import 'package:agg/core/remote/remote_failure.dart';
import 'package:agg/core/remote/supabase_remote_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Cliente Supabase real sobre un transporte falso: ninguna prueba usa la red.
SupabaseClient _buildClient(MockClient transport) => SupabaseClient(
      'https://proyecto.supabase.co',
      'clave-publicable',
      httpClient: transport,
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      // Sin reintentos automáticos: la prueba de fallo de red no espera
      // esperas de backoff.
      postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
    );

http.Response _jsonResponse(
  String body,
  int statusCode, {
  http.Request? request,
}) =>
    http.Response(
      body,
      statusCode,
      // El cliente HTTP falso tiene que devolver la petición original: el SDK
      // de PostgREST la consulta al interpretar la respuesta.
      request: request,
      headers: <String, String>{'content-type': 'application/json'},
    );

void main() {
  test('consulta la tabla pedida y devuelve las filas del servicio', () async {
    Uri? requested;
    final client = _buildClient(MockClient((request) async {
      requested = request.url;
      return _jsonResponse('[{"id":"a1","name":"Efectivo"}]', 200,
          request: request);
    }));
    final RemoteClient remote = SupabaseRemoteClient(client);

    final rows = await remote.selectAll(
      'accounts',
      sort: const RemoteSort('name'),
    );

    expect(rows, <Map<String, Object?>>[
      <String, Object?>{'id': 'a1', 'name': 'Efectivo'},
    ]);
    expect(requested?.path, '/rest/v1/accounts');
    expect(requested?.queryParameters['select'], '*');
    expect(requested?.queryParameters['order'], 'name.asc.nullslast');
  });

  test('inserta la fila pedida y devuelve la fila guardada', () async {
    http.Request? sent;
    final client = _buildClient(MockClient((request) async {
      sent = request;
      return _jsonResponse(
        '{"id":"m1","account_id":"a1","amount":12.5}',
        201,
        request: request,
      );
    }));
    final RemoteClient remote = SupabaseRemoteClient(client);

    final row = await remote.insert('movements', <String, Object?>{
      'account_id': 'a1',
      'amount': '12.50',
    });

    expect(row, <String, Object?>{
      'id': 'm1',
      'account_id': 'a1',
      'amount': 12.5,
    });
    expect(sent?.method, 'POST');
    expect(sent?.url.path, '/rest/v1/movements');
    expect(jsonDecode(sent!.body), <String, Object?>{
      'account_id': 'a1',
      'amount': '12.50',
    });
  });

  test('un fallo de red se informa como fallo reintentable', () async {
    final client = _buildClient(
      MockClient((request) async => throw const SocketException('sin red')),
    );
    final RemoteClient remote = SupabaseRemoteClient(client);

    await expectLater(
      remote.selectAll('accounts'),
      throwsA(
        isA<RemoteFailure>()
            .having(
              (failure) => failure.message,
              'message',
              RemoteFailure.unreachableMessage,
            )
            .having((failure) => failure.canRetry, 'canRetry', isTrue),
      ),
    );
  });

  test('un rechazo del servicio se informa como fallo no reintentable',
      () async {
    final client = _buildClient(
      MockClient(
        (request) async => _jsonResponse(
          '{"message":"permission denied for table accounts","code":"42501"}',
          403,
          request: request,
        ),
      ),
    );
    final RemoteClient remote = SupabaseRemoteClient(client);

    await expectLater(
      remote.selectAll('accounts'),
      throwsA(
        isA<RemoteFailure>()
            .having(
              (failure) => failure.message,
              'message',
              RemoteFailure.rejectedMessage,
            )
            .having((failure) => failure.canRetry, 'canRetry', isFalse),
      ),
    );
  });
}
