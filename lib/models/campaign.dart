import 'package:zikr_app/models/task.dart';

class Campaign {
  final String id;
  final String name;
  final String? description; // Added description field
  final DateTime startDate;
  final DateTime endDate;
  final String createdBy;
  final List<Task> tasks;
  final String category;
  final bool isPublic;
  final String? accessCode;
  final bool isWeekly;

  Campaign({
    required this.id,
    required this.name,
    this.description, // Added to constructor
    required this.startDate,
    required this.endDate,
    required this.createdBy,
    required this.tasks,
    required this.category,
    required this.isPublic,
    this.accessCode,
    required this.isWeekly,
  });

  // Create a Campaign object from JSON data
  factory Campaign.fromJson(Map<String, dynamic> json) {
    final startDateStr = json['start_date'];
    final endDateStr = json['end_date'];

    if (startDateStr == null || endDateStr == null) {
      throw const FormatException('Start date and end date cannot be null');
    }

    final startDate = DateTime.tryParse(startDateStr);
    final endDate = DateTime.tryParse(endDateStr);

    return Campaign(
      id: json['id'],
      name: json['name'],
      description: json['description'], // Parsed description
      startDate: startDate ?? (throw FormatException('Invalid start date format: $startDateStr')),
      endDate: endDate ?? (throw FormatException('Invalid end date format: $endDateStr')),
      createdBy: json['created_by'],
      tasks: (json['tasks'] as List).map((task) => Task.fromJson(task)).toList(),
      category: json['category'] ?? '',
      isPublic: json['is_public'] ?? true,
      accessCode: json['access_code'],
      isWeekly: json['is_weekly'] ?? false,
    );
  }

  // Convert the Campaign object to a JSON map
  Map<String, dynamic> toJson() {
    return {
       'id': id,
       'name': name,
       'description': description, // Included in toJson
       'start_date': startDate.toIso8601String(),
       'end_date': endDate.toIso8601String(),
       'created_by': createdBy,
       'tasks': tasks.map((task) => task.toJson()).toList(),
      'category': category,
      'is_public': isPublic,
      'access_code': accessCode,
      'is_weekly': isWeekly,
    };
  }

  // Create a copy of the Campaign object with optional parameter updates
  Campaign copyWith({
    String? id,
    String? name,
    String? description, // Added to copyWith
    DateTime? startDate,
    DateTime? endDate,
    String? createdBy,
    List<Task>? tasks,
    String? category,
    bool? isPublic,
    String? accessCode,
    bool? isWeekly,
  }) {
    return Campaign(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description, // Copied description
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdBy: createdBy ?? this.createdBy,
      tasks: tasks ?? this.tasks,
      category: category ?? this.category,
      isPublic: isPublic ?? this.isPublic,
      accessCode: accessCode ?? this.accessCode,
      isWeekly: isWeekly ?? this.isWeekly,
    );
  }
}
