class StoryNodeChild {
  final String id;
  final String text;

  StoryNodeChild({
    required this.id,
    required this.text,
  });

  factory StoryNodeChild.fromJson(Map<String, dynamic> json) {
    return StoryNodeChild(
      id: json['id'],
      text: json['text'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
    };
  }
}