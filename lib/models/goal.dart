class Goal {
  final int? id;
  final String goalType;
  final String? title;
  final double targetValue;
  final double currentValue;
  final String unit;
  final DateTime startDate;
  final DateTime targetDate;
  final String status;
  final String? description;
  final int userId;

  Goal({
    this.id,
    required this.goalType,
    this.title,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    required this.startDate,
    required this.targetDate,
    required this.status,
    this.description,
    required this.userId,
  });

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      goalType: json['goalType']?.toString() ?? '',
      title: json['title']?.toString(),
      targetValue: json['targetValue'] != null ? (json['targetValue'] as num).toDouble() : 0.0,
      currentValue: json['currentValue'] != null ? (json['currentValue'] as num).toDouble() : 0.0,
      unit: json['unit']?.toString() ?? '',
      startDate: json['startDate'] is String 
          ? DateTime.parse(json['startDate']) 
          : DateTime.now(),
      targetDate: json['targetDate'] is String 
          ? DateTime.parse(json['targetDate']) 
          : DateTime.now().add(const Duration(days: 30)),
      status: json['status']?.toString() ?? 'ACTIVE',
      description: json['description']?.toString(),
      userId: json['user'] != null && json['user']['id'] != null 
          ? (json['user']['id'] as num).toInt() 
          : 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'goalType': goalType,
      if (title != null) 'title': title,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'unit': unit,
      'startDate': startDate.toIso8601String().split('T')[0],
      'targetDate': targetDate.toIso8601String().split('T')[0],
      'status': status,
      'description': description,
    };
  }

  double get progressPercentage {
    if (targetValue == 0) return 0;
    return (currentValue / targetValue * 100).clamp(0, 100);
  }
}
