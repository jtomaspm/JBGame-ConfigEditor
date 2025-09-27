import 'package:jbgame_config_editor/models/story/story_node_child.dart';

import 'story_node.dart';

class NpcTalkStoryNode extends StoryNode {
  final String npcId;
  final String dialogue;

  NpcTalkStoryNode({
    required super.id,
    required super.children,
    super.backgroundMusic,
    super.backgroundImage,
    required this.npcId,
    required this.dialogue,
  }) : super(
          type: 'npc_talk',
        );

  NpcTalkStoryNode copyWith({String? id,List<StoryNodeChild>? children,String? backgroundMusic,String? backgroundImage,String? npcId,String? dialogue,}) {
    return NpcTalkStoryNode(
      id: id ?? this.id,
      children: children ?? this.children,
      backgroundMusic: backgroundMusic ?? this.backgroundMusic,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      npcId: npcId ?? this.npcId,
      dialogue: dialogue ?? this.dialogue,
    );
  }

  factory NpcTalkStoryNode.fromJson(Map<String, dynamic> json) {
    return NpcTalkStoryNode(
      id: json['id'],
      children: (json['children'] as List<dynamic>? ?? [])
          .map((child) => child is StoryNodeChild
              ? child
              : StoryNodeChild.fromJson(child as Map<String, dynamic>))
          .toList(),
      backgroundMusic: json['backgroundMusic'],
      backgroundImage: json['backgroundImage'],
      npcId: json['npcId'],
      dialogue: json['dialogue'],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'children': children.map((c) => c.toJson()).toList(),
      'backgroundMusic': backgroundMusic,
      'backgroundImage': backgroundImage,
      'npcId': npcId,
      'dialogue': dialogue,
    };
  }
}