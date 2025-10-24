class Meal {
  final int? id;
  final String mealType;
  final double? totalCalories;
  final double? totalProtein;
  final double? totalCarbs;
  final double? totalFat;
  final String? notes;
  final DateTime mealDate;
  final int userId;

  Meal({
    this.id,
    required this.mealType,
    this.totalCalories,
    this.totalProtein,
    this.totalCarbs,
    this.totalFat,
    this.notes,
    required this.mealDate,
    required this.userId,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      mealType: json['mealType']?.toString() ?? '',
      totalCalories: json['totalCalories'] != null ? (json['totalCalories'] as num).toDouble() : null,
      totalProtein: json['totalProtein'] != null ? (json['totalProtein'] as num).toDouble() : null,
      totalCarbs: json['totalCarbs'] != null ? (json['totalCarbs'] as num).toDouble() : null,
      totalFat: json['totalFat'] != null ? (json['totalFat'] as num).toDouble() : null,
      notes: json['notes']?.toString(),
      mealDate: json['mealDate'] is String 
          ? DateTime.parse(json['mealDate']) 
          : DateTime.now(),
      userId: json['user'] != null && json['user']['id'] != null 
          ? (json['user']['id'] as num).toInt() 
          : 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'mealType': mealType,
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalCarbs': totalCarbs,
      'totalFat': totalFat,
      'notes': notes,
      'mealDate': mealDate.toIso8601String().split('T')[0],
    };
  }

  // Helper getters for backward compatibility
  int get calories => totalCalories?.toInt() ?? 0;
  double get protein => totalProtein ?? 0.0;
  double get carbs => totalCarbs ?? 0.0;
  double get fats => totalFat ?? 0.0;
}
