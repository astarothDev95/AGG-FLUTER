/// Un movimiento económico registrado por el usuario.
class Movement {
  const Movement({
    required this.amount,
    required this.date,
    required this.account,
    required this.category,
  });

  final double amount;
  final DateTime date;
  final String account;
  final String category;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Movement &&
          other.amount == amount &&
          other.date == date &&
          other.account == account &&
          other.category == category;

  @override
  int get hashCode => Object.hash(amount, date, account, category);

  @override
  String toString() =>
      'Movement(amount: $amount, date: $date, account: $account, '
      'category: $category)';
}
