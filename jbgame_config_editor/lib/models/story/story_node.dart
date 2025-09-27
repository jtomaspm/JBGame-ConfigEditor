import 'package:jbgame_config_editor/models/story/story_node_child.dart';

import 'npc_talk_story_node.dart';
import 'plot_story_node.dart';

abstract class StoryNode {
  final String id;
  final String type;
  final List<StoryNodeChild> children;
  final String? backgroundMusic;
  final String? backgroundImage;

  StoryNode({
    required this.id,
    required this.type,
    required this.children,
    this.backgroundMusic,
    this.backgroundImage,
  });

  // Deserialize (factory constructor)
  factory StoryNode.fromJson(Map<String, dynamic> json) {
    switch (json['type']) {
      case 'plot':
        return PlotStoryNode.fromJson(json);
      case 'npc_talk':
        return NpcTalkStoryNode.fromJson(json);
      default:
        throw Exception('Unknown StoryNode type: ${json['type']}');
    }
  }

  // Serialize (to JSON)
  Map<String, dynamic> toJson();
}