class BudgetModel {
  final int? id;
  final int categoryId;
  final String categoryName;
  final double targetAmount;
  final String period; // 'daily', 'weekly', 'monthly'
  final int iconCode;
  final int colorValue;

  BudgetModel({
    this.id,
    required this.categoryId,
    required this.categoryName,
    required this.targetAmount,
    required this.period,
    required this.iconCode,
    required this.colorValue,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'category_name': categoryName,
      'target_amount': targetAmount,
      'period': period,
      'icon_code': iconCode,
      'color_value': colorValue,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as int?,
      categoryId: map['category_id'] as int,
      categoryName: map['category_name'] as String,
      targetAmount: (map['target_amount'] as num).toDouble(),
      period: map['period'] as String,
      iconCode: map['icon_code'] as int,
      colorValue: map['color_value'] as int,
    );
  }

  BudgetModel copyWith({
    int? id,
    int? categoryId,
    String? categoryName,
    double? targetAmount,
    String? period,
    int? iconCode,
    int? colorValue,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      targetAmount: targetAmount ?? this.targetAmount,
      period: period ?? this.period,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}
