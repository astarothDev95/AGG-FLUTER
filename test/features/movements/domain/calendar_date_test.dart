import 'package:agg/features/movements/domain/values/calendar_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normaliza una fecha a año, mes y día en hora local', () {
    expect(
      CalendarDate.fromDateTime(DateTime(2024, 3, 15, 23, 59, 59)),
      DateTime(2024, 3, 15),
    );
  });

  test('formatea la fecha como yyyy-MM-dd', () {
    expect(CalendarDate.format(DateTime(2024, 3, 5)), '2024-03-05');
  });

  test('el instante enviado conserva el día calendario local al releerlo', () {
    final date = DateTime(2024, 3, 15);

    final wire = CalendarDate.toWireInstant(date);

    expect(
      wire,
      DateTime(2024, 3, 15).toUtc().toIso8601String(),
    );
    expect(CalendarDate.fromWireInstant(wire), date);
  });

  test('convierte un instante cerca de la medianoche a su fecha local', () {
    final justAfterMidnight = DateTime(2024, 3, 15, 0, 5).toUtc();
    final justBeforeMidnight = DateTime(2024, 3, 14, 23, 55).toUtc();

    expect(
      CalendarDate.fromWireInstant(justAfterMidnight.toIso8601String()),
      DateTime(2024, 3, 15),
    );
    expect(
      CalendarDate.fromWireInstant(justBeforeMidnight.toIso8601String()),
      DateTime(2024, 3, 14),
    );
  });

  test('convierte el mismo instante a fechas distintas según la zona horaria',
      () {
    const instant = '2024-03-15T02:30:00.000Z';

    expect(
      CalendarDate.fromWireInstant(
        instant,
        utcOffset: const Duration(hours: -3),
      ),
      DateTime(2024, 3, 14),
    );
    expect(
      CalendarDate.fromWireInstant(
        instant,
        utcOffset: const Duration(hours: 9),
      ),
      DateTime(2024, 3, 15),
    );
  });

  test('rechaza un valor de instante que no es texto ISO', () {
    expect(
      () => CalendarDate.fromWireInstant(null),
      throwsA(isA<FormatException>()),
    );
  });
}
