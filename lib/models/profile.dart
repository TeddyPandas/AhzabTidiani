class Profile {
  final String id;
  final String? displayName;
  final DateTime createdAt;

  Profile({
    required this.id,
    this.displayName,
    required this.createdAt,
  });

  Profile.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        displayName = map['display_name'],
        createdAt = DateTime.parse(map['created_at']);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'display_name': displayName,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
