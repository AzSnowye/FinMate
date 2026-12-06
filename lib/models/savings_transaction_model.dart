class SavingsTransactionModel {
  final int? id;
  final int savingsGoalId;
  final double amount;
  final String type; // 'deposit' or 'withdraw'
  final DateTime date;
  final String note;

  SavingsTransactionModel({
    this.id,
    required this.savingsGoalId,
    required this.amount,
    required this.type,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'savings_goal_id': savingsGoalId,
      'amount': amount,
      'type': type,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory SavingsTransactionModel.fromMap(Map<String, dynamic> map) {
    return SavingsTransactionModel(
      id: map['id'] as int?,
      savingsGoalId: map['savings_goal_id'] as int,
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] as String,
      date: DateTime.parse(map['date'] as String),
      note: (map['note'] as String?) ?? '',
    );
  }
}
