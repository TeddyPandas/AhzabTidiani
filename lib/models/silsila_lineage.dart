class SilsilaLineage {
  final String id;
  final String silsilaId;
  final String teacherId;
  final String studentId;
  final DateTime createdAt;
  final String? teacherUsername;
  final String? studentUsername;

  SilsilaLineage({
    required this.id,
    required this.silsilaId,
    required this.teacherId,
    required this.studentId,
    required this.createdAt,
    this.teacherUsername,
    this.studentUsername,
  });

  factory SilsilaLineage.fromJson(Map<String, dynamic> json) {
    // Extract username from nested profiles object
    final teacherProfile = json['teacher']?['profiles'];
    final studentProfile = json['student']?['profiles'];

    return SilsilaLineage(
      id: json['id'],
      silsilaId: json['silsila_id'],
      teacherId: json['teacher_id'],
      studentId: json['student_id'],
      createdAt: DateTime.parse(json['created_at']),
      teacherUsername: teacherProfile != null && teacherProfile.isNotEmpty
          ? teacherProfile[0]['username']
          : null, // Access username from the first item in the list
      studentUsername: studentProfile != null && studentProfile.isNotEmpty
          ? studentProfile[0]['username']
          : null, // Access username from the first item in the list
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'silsila_id': silsilaId,
      'teacher_id': teacherId,
      'student_id': studentId,
      'created_at': createdAt.toIso8601String(),
      // No need to include usernames in toJson for database persistence, as they are derived.
    };
  }
}
