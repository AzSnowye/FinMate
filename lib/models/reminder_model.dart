class ReminderModel {
  final int? id;
  final String title;
  final String time; // 'HH:mm'
  final String frequency; // 'daily', 'weekly'
  final bool isEnabled;

  ReminderModel({
    this.id,
    required this.title,
    required this.time,
    this.frequency = 'daily',
    this.isEnabled = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'time': time,
      'frequency': frequency,
      'is_enabled': isEnabled ? 1 : 0,
    };
  }

  factory ReminderModel.fromMap(Map<String, dynamic> map) {
    return ReminderModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      time: map['time'] as String,
      frequency: map['frequency'] as String,
      isEnabled: (map['is_enabled'] as int) == 1,
    );
  }

  ReminderModel copyWith({
    int? id,
    String? title,
    String? time,
    String? frequency,
    bool? isEnabled,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      time: time ?? this.time,
      frequency: frequency ?? this.frequency,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}
