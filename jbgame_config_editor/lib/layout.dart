import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:jbgame_config_editor/models/npc/npc.dart';
import 'package:jbgame_config_editor/models/story/story_node.dart';
import '../services/file_service.dart';
import 'pages/home.dart';
import 'pages/npc.dart';
import 'pages/story.dart';

class Layout extends StatefulWidget {
  const Layout({super.key});

  @override
  State<Layout> createState() => _LayoutState();
}

class _LayoutState extends State<Layout> {
  String? resourcesPath;
  Map<String, StoryNode> story = {};
  Map<String, Npc> npcs = {};
  int currentIndex = 0;

  FileService? get fileService =>
      resourcesPath != null ? FileService(resourcesPath!) : null;

  Future<void> pickResourcesFolder() async {
    final result = await FilePicker.platform.getDirectoryPath();
    if (result != null) {
      setState(() => resourcesPath = result);
      await loadAllJsons();
    }
  }

  Future<void> loadAllJsons() async {
    if (fileService == null) return;
    story = await fileService!.loadStoryNodes();
    npcs = await fileService!.loadNpcs();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomePage(
        resourcesPath: resourcesPath,
        onPickFolder: pickResourcesFolder,
      ),
      StoryPage(
        title: "Story",
        data: story,
        onSave: () => fileService!.saveStoryNodes(story),
      ),
      NpcPage(
        title: "NPCs",
        data: npcs,
        onSave: () => fileService!.saveNpcs(npcs),
      ),
    ];

    return Scaffold(
      body: tabs[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: "Home"),
          NavigationDestination(icon: Icon(Icons.book), label: "Story"),
          NavigationDestination(icon: Icon(Icons.people), label: "NPCs"),
        ],
        onDestinationSelected: (index) {
          setState(() => currentIndex = index);
        },
      ),
    );
  }
}