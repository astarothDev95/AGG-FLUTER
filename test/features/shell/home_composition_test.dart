import 'package:agg/app.dart';
import 'package:agg/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/doubles/auth_doubles.dart';
import '../home/doubles/home_doubles.dart';

void main() {
  testWidgets('Inicio recibe los datos remotos a través de los providers',
      (tester) async {
    final now = DateTime.now();
    final client = FakeRemoteClient(
      rows: <String, List<Map<String, Object?>>>{
        'categories': <Map<String, Object?>>[
          categoryRow(id: 'food', name: 'Comida', type: 'expense'),
          categoryRow(id: 'salary', name: 'Sueldo', type: 'income'),
        ],
        'movements': <Map<String, Object?>>[
          movementRow(
            id: 'm1',
            categoryId: 'salary',
            type: 'income',
            amount: '1000.00',
            date: DateTime(now.year, now.month, 1),
          ),
          movementRow(
            id: 'm2',
            categoryId: 'food',
            type: 'expense',
            amount: '200.50',
            date: DateTime(now.year, now.month, 2),
          ),
        ],
      },
    );

    await tester.pumpWidget(
      AggApp(
        movementRepository: FakeMovementRepository(),
        authRepository: FakeAuthRepository(
          session: const AuthSession(
            userId: 'u1',
            email: 'ana@example.com',
            displayName: 'Danny',
          ),
        ),
        remoteClient: client,
      ),
    );
    await tester.pumpAndSettle();

    expect(client.selectCalls, greaterThan(0));
    expect(find.text('Hola, Danny 👋'), findsOneWidget);
    expect(find.text('Balance actual'), findsOneWidget);
    expect(find.text(r'$799.50'), findsOneWidget);
    expect(find.text(r'$1,000.00'), findsOneWidget);
    expect(find.text(r'$200.50'), findsWidgets);
    expect(find.text('Gastos por categoría'), findsOneWidget);
    expect(find.text('Comida'), findsOneWidget);
  });
}
