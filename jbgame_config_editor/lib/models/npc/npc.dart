class Npc {
  final String id;
  final String name;
  final String? description;
  final Map<String, String> images; // e.g. { "happy": "happy.png" }

  Npc({
    required this.id,
    required this.name,
    this.description,
    required this.images,
  });


  Npc copyWith({
    String? id,
    String? name,
    String? description,
    Map<String, String>? images,
  }) {
    return Npc(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      images: images ?? this.images,
    );
  }

  factory Npc.fromJson(Map<String, dynamic> json) {
    return Npc(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      images: Map<String, String>.from(json['images']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'images': images,
    };
  }
}
