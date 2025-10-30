// Formerly UserCampaignTask.dart
import 'package:zikr_app/models/task.dart';

class UserTask {
  final String id;
  final String userId;
  final String taskId; // campaignId is removed as it's redundant
  final int subscribedQuantity;
  final int completedQuantity;
  final DateTime createdAt; // RENAMED from joinedDate for consistency
  final bool isCompleted;

  // ADDED: It's useful to have the full Task object available.
  final Task? taskDetails;

  UserTask({
    required this.id,
    required this.userId,
    required this.taskId,
    required this.subscribedQuantity,
    this.completedQuantity = 0,
    required this.createdAt,
    this.isCompleted = false,
    this.taskDetails, // Added to constructor
  });

  factory UserTask.fromJson(Map<String, dynamic> json) {
    return UserTask(
      id: json['id'],
      userId: json['user_id'],
      taskId: json['task_id'],
      subscribedQuantity: json['subscribed_quantity'],
      completedQuantity: json['completed_quantity'] ?? 0,
      createdAt: DateTime.parse(json['created_at']), // CHANGED from joined_date
      isCompleted: json['is_completed'] ?? false,
      // The backend API can join the task details for convenience
      taskDetails: json['tasks'] != null ? Task.fromJson(json['tasks']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      // 'id' is typically not sent on create
      // 'user_id' is handled by auth, so not needed in the body
      'task_id': taskId,
      'subscribed_quantity': subscribedQuantity,
      // completed_quantity is updated via a separate endpoint
    };
  }

  UserTask copyWith({
    String? id,
    String? userId,
    String? taskId,
    int? subscribedQuantity,
    int? completedQuantity,
    DateTime? createdAt,
    bool? isCompleted,
    Task? taskDetails,
  }) {
    return UserTask(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      taskId: taskId ?? this.taskId,
      subscribedQuantity: subscribedQuantity ?? this.subscribedQuantity,
      completedQuantity: completedQuantity ?? this.completedQuantity,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      taskDetails: taskDetails ?? this.taskDetails,
    );
  }
}
