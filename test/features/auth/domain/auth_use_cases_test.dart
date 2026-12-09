import 'package:agg/features/auth/domain/failures/invalid_auth_input_exception.dart';
import 'package:agg/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:agg/features/auth/domain/use_cases/sign_up_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../doubles/auth_doubles.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() {
    repository = FakeAuthRepository(session: testSession);
  });

  group('SignInUseCase', () {
    test('recorta el correo y entrega las credenciales al repositorio',
        () async {
      final session = await SignInUseCase(repository)(
        email: '  ana@example.com ',
        password: 'secreta',
      );

      expect(session, testSession);
      expect(repository.emails, <String>['ana@example.com']);
      expect(repository.passwords, <String>['secreta']);
    });

    test('exige el correo sin llamar al repositorio', () async {
      await expectLater(
        SignInUseCase(repository)(email: '   ', password: 'secreta'),
        throwsA(
          isA<InvalidAuthInputException>()
              .having((error) => error.message, 'message',
                  'Ingresá tu correo electrónico.'),
        ),
      );
      expect(repository.signInCalls, 0);
    });

    test('exige un correo con forma válida', () async {
      await expectLater(
        SignInUseCase(repository)(email: 'ana.example.com', password: 'secreta'),
        throwsA(
          isA<InvalidAuthInputException>().having((error) => error.message,
              'message', 'Ingresá un correo electrónico válido.'),
        ),
      );
      expect(repository.signInCalls, 0);
    });

    test('exige la contraseña', () async {
      await expectLater(
        SignInUseCase(repository)(email: 'ana@example.com', password: ''),
        throwsA(
          isA<InvalidAuthInputException>()
              .having((error) => error.message, 'message', 'Ingresá tu contraseña.'),
        ),
      );
      expect(repository.signInCalls, 0);
    });

    test('exige una contraseña de al menos seis caracteres', () async {
      await expectLater(
        SignInUseCase(repository)(email: 'ana@example.com', password: '12345'),
        throwsA(
          isA<InvalidAuthInputException>().having((error) => error.message,
              'message', 'La contraseña debe tener al menos 6 caracteres.'),
        ),
      );
      expect(repository.signInCalls, 0);
    });
  });

  group('SignUpUseCase', () {
    test('registra la cuenta con el correo normalizado', () async {
      repository.signUpResponses.add(testSession);

      final session = await SignUpUseCase(repository)(
        email: '  ana@example.com ',
        password: 'secreta',
      );

      expect(session, testSession);
      expect(repository.emails, <String>['ana@example.com']);
      expect(repository.passwords, <String>['secreta']);
      expect(repository.signUpCalls, 1);
    });

    test('devuelve nulo cuando el servicio pide confirmar el correo', () async {
      final session = await SignUpUseCase(repository)(
        email: 'ana@example.com',
        password: 'secreta',
      );

      expect(session, isNull);
      expect(repository.signUpCalls, 1);
    });

    test('exige el correo sin llamar al repositorio', () async {
      await expectLater(
        SignUpUseCase(repository)(email: '', password: 'secreta'),
        throwsA(
          isA<InvalidAuthInputException>()
              .having((error) => error.message, 'message',
                  'Ingresá tu correo electrónico.'),
        ),
      );
      expect(repository.signUpCalls, 0);
    });

    test('exige un correo con forma válida', () async {
      await expectLater(
        SignUpUseCase(repository)(email: 'ana@', password: 'secreta'),
        throwsA(
          isA<InvalidAuthInputException>().having((error) => error.message,
              'message', 'Ingresá un correo electrónico válido.'),
        ),
      );
      expect(repository.signUpCalls, 0);
    });

    test('exige la contraseña', () async {
      await expectLater(
        SignUpUseCase(repository)(email: 'ana@example.com', password: '   '),
        throwsA(
          isA<InvalidAuthInputException>()
              .having((error) => error.message, 'message', 'Ingresá tu contraseña.'),
        ),
      );
      expect(repository.signUpCalls, 0);
    });

    test('exige una contraseña de al menos seis caracteres', () async {
      await expectLater(
        SignUpUseCase(repository)(email: 'ana@example.com', password: '123'),
        throwsA(
          isA<InvalidAuthInputException>().having((error) => error.message,
              'message', 'La contraseña debe tener al menos 6 caracteres.'),
        ),
      );
      expect(repository.signUpCalls, 0);
    });
  });
}
