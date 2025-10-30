import 'package:zikr_app/models/task.dart';

class Campaign {
  final String id;
  final String name;
  final String? description;
  final DateTime startDate;
  final DateTime endDate;
  final String? createdById;
  final String? createdByName;
  final List<Task> tasks;
  final String? category;
  final bool isPublic;
  final String? accessCode;
  final bool isWeekly;

  Campaign({
    required this.id,
    required this.name,
    this.description,
    required this.startDate,
    required this.endDate,
    this.createdById,
    this.createdByName,
    this.tasks = const [],
    this.category,
    this.isPublic = true,
    this.accessCode,
    this.isWeekly = false,
  });

  Campaign copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    String? createdById,
    String? createdByName,
    List<Task>? tasks,
    String? category,
    bool? isPublic,
    String? accessCode,
    bool? isWeekly,
  }) {
    return Campaign(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdById: createdById ?? this.createdById,
      createdByName: createdByName ?? this.createdByName,
      tasks: tasks ?? this.tasks,
      category: category ?? this.category,
      isPublic: isPublic ?? this.isPublic,
      accessCode: accessCode ?? this.accessCode,
      isWeekly: isWeekly ?? this.isWeekly,
    );
  }

  factory Campaign.fromJson(Map<String, dynamic> json) {
    final tasksJson = json['tasks'];
    List<Task> tasks = [];
    if (tasksJson is List) {
      tasks = tasksJson
          .map((e) => Task.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else if (tasksJson is Map && tasksJson.containsKey('data')) {
      // supabase nested select might return { data: [...] }
      final data = tasksJson['data'];
      if (data is List) {
        tasks = data
            .map((e) => Task.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return Campaign(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: json['description']?.toString(),
      startDate: DateTime.tryParse(
              (json['start_date'] ?? json['startDate'])?.toString() ?? '') ??
          DateTime.now(),
      endDate: DateTime.tryParse(
              (json['end_date'] ?? json['endDate'])?.toString() ?? '') ??
          DateTime.now(),
      createdById: (json['created_by'] ?? json['createdById'])?.toString(),
      createdByName: (json['creator_name'] ??
              json['created_by_name'] ??
              json['createdByName'])
          ?.toString(),
      tasks: tasks,
      category: json['category']?.toString(),
      isPublic: (json['is_public'] ?? json['isPublic'] ?? true) as bool,
      accessCode: json['access_code']?.toString(),
      isWeekly: (json['is_weekly'] ?? json['isWeekly'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'created_by': createdById,
      'creator_name': createdByName,
      'tasks': tasks.map((t) => t.toJson()).toList(),
      'category': category,
      'is_public': isPublic,
      'access_code': accessCode,
      'is_weekly': isWeekly,
    };
  }
}
