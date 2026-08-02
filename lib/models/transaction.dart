enum TransactionType { income, expense }

class Transaction {
  int? id;
  double amount;
  String category;
  DateTime date;
  String description;
  TransactionType type;

  Transaction({
    this.id,
    required this.amount,
    required this.category,
    required this.date,
    required this.description,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
      'type': type == TransactionType.income ? 0 : 1,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      amount: map['amount'],
      category: map['category'],
      date: DateTime.parse(map['date']),
      description: map['description'],
      type: map['type'] == 0 ? TransactionType.income : TransactionType.expense,
    );
  }
}