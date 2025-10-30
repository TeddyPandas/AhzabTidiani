class Silsila {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final DateTime createdAt;

  Silsila({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.createdAt,
  });

  factory Silsila.fromJson(Map<String, dynamic> json) {
    return Silsila(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
