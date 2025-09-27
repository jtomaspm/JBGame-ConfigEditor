import 'dart:convert';
import 'dart:io';

import '../models/npc/npc.dart';
import '../models/story/story_node.dart';

class FileService {
  final String resourcesPath;

  FileService(this.resourcesPath);

  Future<Map<String, StoryNode>> loadStoryNodes() async {
    final file = File("$resourcesPath/Config/story.json");

    if (!await file.exists()) {
      return {};
    }

    final content = await file.readAsString();
    final Map<String, dynamic> jsonData = jsonDecode(content);

    return jsonData.map((key, value) =>
        MapEntry(key, StoryNode.fromJson(value as Map<String, dynamic>)));
  }

  Future<void> saveStoryNodes(Map<String, StoryNode> nodes) async {
    final file = File("$resourcesPath/Config/story.json");

    final jsonData = nodes.map((key, value) => MapEntry(key, value.toJson()));

    await file.writeAsString(JsonEncoder.withIndent('  ').convert(jsonData));
  }

  Future<Map<String, Npc>> loadNpcs() async {
    final file = File("$resourcesPath/Config/npc.json");

    if (!await file.exists()) {
      return {};
    }

    final content = await file.readAsString();
    final Map<String, dynamic> jsonData = jsonDecode(content);

    return jsonData.map((key, value) =>
        MapEntry(key, Npc.fromJson(value as Map<String, dynamic>)));
  }

  Future<void> saveNpcs(Map<String, Npc> npcs) async {
    final file = File("$resourcesPath/Config/npc.json");

    final jsonData = npcs.map((key, value) => MapEntry(key, value.toJson()));

    await file.writeAsString(JsonEncoder.withIndent('  ').convert(jsonData));
  }
}
