class Silsila {
  final String id;
  final String userId;
  final String teacherId;
  final DateTime createdAt;

  Silsila({
    required this.id,
    required this.userId,
    required this.teacherId,
    required this.createdAt,
  });

  Silsila.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        userId = map['user_id'],
        teacherId = map['teacher_id'],
        createdAt = DateTime.parse(map['created_at']);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'teacher_id': teacherId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Silsila copyWith({
    String? id,
    String? userId,
    String? teacherId,
    DateTime? createdAt,
  }) {
    return Silsila(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      teacherId: teacherId ?? this.teacherId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
