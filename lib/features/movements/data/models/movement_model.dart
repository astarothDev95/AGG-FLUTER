import '../../domain/entities/movement.dart';

/// Representación persistida de un [Movement].
class MovementModel {
  const MovementModel({
    required this.amount,
    required this.date,
    required this.account,
    required this.category,
  });

  factory MovementModel.fromEntity(Movement movement) => MovementModel(
        amount: movement.amount,
        date: movement.date,
        account: movement.account,
        category: movement.category,
      );

  factory MovementModel.fromJson(Map<String, dynamic> json) => MovementModel(
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
        account: json['account'] as String,
        category: json['category'] as String,
      );

  final double amount;
  final DateTime date;
  final String account;
  final String category;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'amount': amount,
        'date': date.toIso8601String(),
        'account': account,
        'category': category,
      };

  Movement toEntity() => Movement(
        amount: amount,
        date: date,
        account: account,
        category: category,
      );
}
