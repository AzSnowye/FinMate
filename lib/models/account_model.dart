class AccountModel {
  final int? id;
  final String name;
  final String type; // 'cash', 'bank', 'ewallet'
  final double balance;
  final int iconCode;
  final int colorValue;

  AccountModel({
    this.id,
    required this.name,
    required this.type,
    this.balance = 0.0,
    required this.iconCode,
    required this.colorValue,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'balance': balance,
      'icon_code': iconCode,
      'color_value': colorValue,
    };
  }

  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      balance: (map['balance'] as num).toDouble(),
      iconCode: map['icon_code'] as int,
      colorValue: map['color_value'] as int,
    );
  }

  AccountModel copyWith({
    int? id,
    String? name,
    String? type,
    double? balance,
    int? iconCode,
    int? colorValue,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}
