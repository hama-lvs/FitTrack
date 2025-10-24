class Activity {
  final int? id;
  final String activityName;
  final String activityType;
  final int? duration;
  final double? caloriesBurned;
  final double? distance;
  final String? notes;
  final DateTime startTime;
  final int userId;

  Activity({
    this.id,
    required this.activityName,
    required this.activityType,
    this.duration,
    this.caloriesBurned,
    this.distance,
    this.notes,
    required this.startTime,
    required this.userId,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      activityName: json['activityName']?.toString() ?? '',
      activityType: json['activityType']?.toString() ?? '',
      duration: json['duration'] != null ? (json['duration'] as num?)?.toInt() : null,
      caloriesBurned: json['caloriesBurned'] != null ? (json['caloriesBurned'] as num).toDouble() : null,
      distance: json['distance'] != null ? (json['distance'] as num).toDouble() : null,
      notes: json['notes']?.toString(),
      startTime: json['startTime'] is String 
          ? DateTime.parse(json['startTime']) 
          : DateTime.now(),
      userId: json['user'] != null && json['user']['id'] != null 
          ? (json['user']['id'] as num).toInt() 
          : 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'activityName': activityName,
      'activityType': activityType,
      'duration': duration,
      'caloriesBurned': caloriesBurned,
      'distance': distance,
      'notes': notes,
      'startTime': startTime.toIso8601String().split('T')[0],
    };
  }

  // Helper getter for backward compatibility
  DateTime get activityDate => startTime;
}
