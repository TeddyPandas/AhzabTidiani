class Task {
  final String id;
  final String name;
  final int totalNumber;
  final int remainingNumber;
  final int dailyGoal;

  Task({
    required this.id,
    required this.name,
    required this.totalNumber,
    required this.remainingNumber,
    required this.dailyGoal,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    final totalNumber = json['total_number'];
    final remainingNumber = json['remaining_number'];
    final dailyGoal = json['daily_goal'] ?? 0;

    if (totalNumber is! int || totalNumber < 0) {
      throw FormatException('Invalid totalNumber: $totalNumber');
    }
    if (remainingNumber is! int || remainingNumber < 0) {
      throw FormatException('Invalid remainingNumber: $remainingNumber');
    }
    if (dailyGoal is! int || dailyGoal < 0) {
      throw FormatException('Invalid dailyGoal: $dailyGoal');
    }

    return Task(
      id: json['id'],
      name: json['name'],
      totalNumber: totalNumber,
      remainingNumber: remainingNumber,
      dailyGoal: dailyGoal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'total_number': totalNumber,
      'remaining_number': remainingNumber,
      'daily_goal': dailyGoal,
   };
  }

  Task copyWith({
    String? id,
    String? name,
    int? totalNumber,
    int? remainingNumber,
    int? dailyGoal,
  }) {
    return Task(
      id: id ?? this.id,
      name: name ?? this.name,
      totalNumber: totalNumber ?? this.totalNumber,
      remainingNumber: remainingNumber ?? this.remainingNumber,
      dailyGoal: dailyGoal ?? this.dailyGoal,
    );
  }
}
