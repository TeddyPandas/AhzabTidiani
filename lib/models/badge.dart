class Badge {

  final String id;
  final String name;
  final String description;
  final String imageUrl;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
  });


  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      imageUrl: json['image_url'],

 );

  }
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'image_url': imageUrl,
      };
}