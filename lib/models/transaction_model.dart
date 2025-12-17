// models/transaction_model.dart
class TransactionModel {
  bool isExpense;
  String category;
  int amount;
  DateTime date;
  String? id; // dari API, sebagai identifier unik

  TransactionModel({
    required this.isExpense,
    required this.category,
    required this.amount,
    required this.date,
    this.id,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'],
        isExpense: json['isExpense'] as bool,
        category: json['category'] as String,
        amount: json['amount'] as int,
        date: DateTime.parse(json['date'] as String),
      );

  Map<String, dynamic> toJson() => {
    'isExpense': isExpense,
    'category': category,
    'amount': amount,
    'date': date.toIso8601String(),
  };
}
