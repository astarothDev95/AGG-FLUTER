import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/values/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('expone tipo, monto, categoría y fecha local inmutables', () {
    final date = DateTime(2024, 2, 29);
    final transaction = FinanceTransaction(
      type: FinanceTransactionType.expense,
      amount: Money.parse('12,50'),
      categoryId: 'food',
      date: date,
    );

    expect(transaction.type, FinanceTransactionType.expense);
    expect(transaction.amount, const Money.fromCents(1250));
    expect(transaction.categoryId, 'food');
    expect(transaction.date, date);
    expect(transaction.type == FinanceTransactionType.income, isFalse);
  });

  test('igualdad y hash incluyen todos sus campos', () {
    final a = FinanceTransaction(
      type: FinanceTransactionType.income,
      amount: const Money.fromCents(800),
      categoryId: 'salary',
      date: DateTime(2025, 1, 31),
    );
    final b = FinanceTransaction(
      type: FinanceTransactionType.income,
      amount: const Money.fromCents(800),
      categoryId: 'salary',
      date: DateTime(2025, 1, 31),
    );
    final changed = FinanceTransaction(
      type: FinanceTransactionType.expense,
      amount: const Money.fromCents(800),
      categoryId: 'salary',
      date: DateTime(2025, 1, 31),
    );

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == changed, isFalse);
    expect(
      a ==
          FinanceTransaction(
            type: FinanceTransactionType.income,
            amount: const Money.fromCents(800),
            categoryId: 'salary',
            date: DateTime(2025, 2, 1),
          ),
      isFalse,
    );
  });
}
