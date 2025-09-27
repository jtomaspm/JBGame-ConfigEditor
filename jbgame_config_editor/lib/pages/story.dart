import 'package:flutter/material.dart';

import '../components/config_node.dart';
import '../components/story_node_editor.dart';
import '../models/story/plot_story_node.dart';
import '../models/story/story_node.dart';

class StoryPage extends StatefulWidget {
  final String title;
  final Map<String, StoryNode> data;
  final VoidCallback onSave;

  const StoryPage({
    super.key,
    required this.title,
    required this.data,
    required this.onSave,
  });

  @override
  State<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage> {
  String searchQuery = "";

  Future<StoryNode?> _openNodeEditor(StoryNode node) async {
    return await showDialog<StoryNode>(
      context: context,
      builder: (_) => StoryNodeEditor(
        data: node,
        onAddChildNode: _addDefaultChildNode,
        onOpenChildNode: _openChildNodeEditor,
        onSave: _saveNode,
      ),
    );
  }

  void _addDefaultChildNode(String childId) {
    if (!widget.data.containsKey(childId)) {
      widget.data[childId] = PlotStoryNode(
        id: childId,
        children: [],
        plot: "",
      );
    }
  }

  void _saveNode(String originalId, StoryNode story) {
    if (originalId != story.id) {
      if (widget.data.containsKey(story.id)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("ID '${story.id}' already exists!")),
        );
        return;
      }
      widget.data.remove(originalId);
    }
    Navigator.pop(context, story);
  }

  Future<StoryNode?> _openChildNodeEditor(String childId) async {
    _addDefaultChildNode(childId);

    return _openNodeEditor(widget.data[childId]!);
  }

  @override
  Widget build(BuildContext context) {
    final allData = widget.data.values;

    final filteredData = allData.where((item) {
      final id = item.id.toLowerCase();
      return id.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: widget.onSave,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search by ID...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              onChanged: (val) {
                setState(() => searchQuery = val);
              },
            ),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth > 800
              ? 6
              : constraints.maxWidth > 500
                  ? 4
                  : 1;

          return GridView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filteredData.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: 1.3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              final item = filteredData[index];
              return ConfigNode(
                title: item.id,
                onTap: () async {
                  final updatedNode = await _openNodeEditor(item);
                  if (updatedNode != null) {
                    setState(() {
                      widget.data[updatedNode.id] = updatedNode;
                    });
                  }
                },
                onDelete: () {
                  setState(() {
                    widget.data.remove(item.id);
                  });
                },
                children: [],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newId = "new_${widget.data.length}";
          final newNode = PlotStoryNode(
            id: newId,
            children: [],
            plot: "",
          );

          final updatedNode = await _openNodeEditor(newNode);

          if (updatedNode != null) {
            setState(() {
              widget.data[updatedNode.id] = updatedNode;
            });
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
