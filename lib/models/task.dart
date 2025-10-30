import 'package:flutter/foundation.dart';

class Task {
  final String id;
  final String name;
  final int totalNumber;
  final int remainingNumber;
  final int? dailyGoal;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Task({
    required this.id,
    required this.name,
    required this.totalNumber,
    required this.remainingNumber,
    this.dailyGoal,
    this.createdAt,
    this.updatedAt,
  });

  Task copyWith({
    String? id,
    String? name,
    int? totalNumber,
    int? remainingNumber,
    int? dailyGoal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      name: name ?? this.name,
      totalNumber: totalNumber ?? this.totalNumber,
      remainingNumber: remainingNumber ?? this.remainingNumber,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: (json['id'] ?? json['task_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      totalNumber: (json['total_number'] ?? json['totalNumber'] ?? 0) as int,
      remainingNumber: (json['remaining_number'] ??
          json['remainingNumber'] ??
          json['remaining'] ??
          0) as int,
      dailyGoal: json['daily_goal'] ?? json['dailyGoal'] != null
          ? (json['daily_goal'] ?? json['dailyGoal']) as int
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'total_number': totalNumber,
      'remaining_number': remainingNumber,
      'daily_goal': dailyGoal,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  String toString() => 'Task($id, $name, remaining: $remainingNumber)';
}
