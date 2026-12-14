import '../values/money.dart';

/// Tipo de movimiento financiero.
enum FinanceTransactionType { income, expense }

/// Entrada mínima e inmutable de un movimiento para los cálculos del dominio.
///
/// Las tareas posteriores mapean las filas remotas a este valor: no conoce
/// Supabase ni la interfaz, y la fecha es la fecha local del movimiento.
class FinanceTransaction {
  const FinanceTransaction({
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.date,
  });

  final FinanceTransactionType type;
  final Money amount;
  final String categoryId;
  final DateTime date;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinanceTransaction &&
          other.type == type &&
          other.amount == amount &&
          other.categoryId == categoryId &&
          other.date == date;

  @override
  int get hashCode => Object.hash(type, amount, categoryId, date);

  @override
  String toString() =>
      'FinanceTransaction(type: $type, amount: ${amount.format()}, '
      'categoryId: $categoryId, date: $date)';
}
