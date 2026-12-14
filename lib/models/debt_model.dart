class DebtModel {
  final int? id;
  final String personName;
  final String title;
  final double amount;
  final double paidAmount;
  final String type; // 'payable' (Hutang Saya) or 'receivable' (Piutang)
  final DateTime? dueDate;
  final bool isPaid;
  final String note;
  final DateTime createdAt;

  DebtModel({
    this.id,
    required this.personName,
    required this.title,
    required this.amount,
    this.paidAmount = 0.0,
    required this.type,
    this.dueDate,
    this.isPaid = false,
    this.note = '',
    required this.createdAt,
  });

  double get remainingAmount {
    final rem = amount - paidAmount;
    return rem < 0 ? 0.0 : rem;
  }

  double get progress {
    if (amount <= 0) return 0.0;
    final ratio = paidAmount / amount;
    return ratio > 1.0 ? 1.0 : ratio;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'person_name': personName,
      'title': title,
      'amount': amount,
      'paid_amount': paidAmount,
      'type': type,
      'due_date': dueDate?.toIso8601String(),
      'is_paid': isPaid ? 1 : 0,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'] as int?,
      personName: map['person_name'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] as String,
      dueDate: map['due_date'] != null ? DateTime.parse(map['due_date'] as String) : null,
      isPaid: (map['is_paid'] as int?) == 1,
      note: (map['note'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  DebtModel copyWith({
    int? id,
    String? personName,
    String? title,
    double? amount,
    double? paidAmount,
    String? type,
    DateTime? dueDate,
    bool? clearDueDate,
    bool? isPaid,
    String? note,
    DateTime? createdAt,
  }) {
    return DebtModel(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      type: type ?? this.type,
      dueDate: clearDueDate == true ? null : (dueDate ?? this.dueDate),
      isPaid: isPaid ?? this.isPaid,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
