import 'package:agg/core/config/supabase_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sin --dart-define informa la configuración que falta', () {
    expect(
      SupabaseConfig.fromEnvironment,
      throwsA(
        isA<MissingSupabaseConfigurationException>()
            .having(
              (error) => error.message,
              'message',
              contains('--dart-define=SUPABASE_URL'),
            )
            .having(
              (error) => error.message,
              'message',
              contains('--dart-define=SUPABASE_PUBLISHABLE_KEY'),
            ),
      ),
    );
  });

  test('una URL vacía se informa nombrando solo SUPABASE_URL', () {
    expect(
      () => SupabaseConfig(url: '  ', publishableKey: 'clave-publicable'),
      throwsA(
        isA<MissingSupabaseConfigurationException>()
            .having(
              (error) => error.message,
              'message',
              contains('--dart-define=SUPABASE_URL'),
            )
            .having(
              (error) => error.message,
              'message',
              isNot(contains('SUPABASE_PUBLISHABLE_KEY')),
            ),
      ),
    );
  });

  test('una clave vacía se informa nombrando solo la clave', () {
    expect(
      () => SupabaseConfig(url: 'https://proyecto.supabase.co', publishableKey: ''),
      throwsA(
        isA<MissingSupabaseConfigurationException>()
            .having(
              (error) => error.message,
              'message',
              contains('--dart-define=SUPABASE_PUBLISHABLE_KEY'),
            )
            .having(
              (error) => error.message,
              'message',
              isNot(contains('SUPABASE_URL')),
            ),
      ),
    );
  });

  test('acepta la configuración completa y recorta los espacios', () {
    final config = SupabaseConfig(
      url: ' https://proyecto.supabase.co ',
      publishableKey: ' clave-publicable ',
    );

    expect(config.url, 'https://proyecto.supabase.co');
    expect(config.publishableKey, 'clave-publicable');
  });

  test('los nombres de los --dart-define son los documentados', () {
    expect(SupabaseConfig.urlDefine, 'SUPABASE_URL');
    expect(SupabaseConfig.publishableKeyDefine, 'SUPABASE_PUBLISHABLE_KEY');
  });
}
