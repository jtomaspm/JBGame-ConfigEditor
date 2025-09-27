import 'package:jbgame_config_editor/models/story/story_node_child.dart';

import 'story_node.dart';

class PlotStoryNode extends StoryNode {
  final String plot;

  PlotStoryNode({
    required super.id,
    required super.children,
    super.backgroundMusic,
    super.backgroundImage,
    required this.plot,
  }) : super(
          type: 'plot',
        );


  PlotStoryNode copyWith({
    String? id,
    List<StoryNodeChild>? children,
    String? backgroundMusic,
    String? backgroundImage,
    String? plot,
  }) {
    return PlotStoryNode(
      id: id ?? this.id,
      children: children ?? this.children,
      backgroundMusic: backgroundMusic ?? this.backgroundMusic,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      plot: plot ?? this.plot,
    );
  }

  factory PlotStoryNode.fromJson(Map<String, dynamic> json) {
    return PlotStoryNode(
      id: json['id'],
      children: (json['children'] as List<dynamic>? ?? [])
          .map((child) => child is StoryNodeChild
              ? child
              : StoryNodeChild.fromJson(child as Map<String, dynamic>))
          .toList(),
      backgroundMusic: json['backgroundMusic'],
      backgroundImage: json['backgroundImage'],
      plot: json['plot'],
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
      'plot': plot,
    };
  }
}