import 'package:flutter/material.dart';
import 'package:jbgame_config_editor/models/story/story_node_child.dart';
import '../models/story/npc_talk_story_node.dart';
import '../models/story/plot_story_node.dart';
import '../models/story/story_node.dart';

class StoryNodeEditor extends StatefulWidget {
  final StoryNode data;
  final Function(String, StoryNode) onSave;
  final void Function(String) onAddChildNode;
  final Future<StoryNode?> Function(String)? onOpenChildNode;

  const StoryNodeEditor({
    super.key,
    required this.data,
    required this.onSave,
    required this.onAddChildNode,
    required this.onOpenChildNode,
  });

  @override
  State<StoryNodeEditor> createState() => _StoryNodeEditorState();
}

class _StoryNodeEditorState extends State<StoryNodeEditor> {
  late Map<String, dynamic> editableJson;
  late final String originalId = widget.data.id;

  String selectedTab = "Config";

  // Controllers for fields
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    editableJson = Map<String, dynamic>.from(widget.data.toJson());
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _getController(String key, String initial) {
    if (_controllers.containsKey(key)) {
      return _controllers[key]!;
    } else {
      final controller = TextEditingController(text: initial);
      controller.addListener(() {
        editableJson[key] = controller.text;
      });
      _controllers[key] = controller;
      return controller;
    }
  }

  Widget _buildTextField({
    required String keyName,
    required String label,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: _getController(keyName, editableJson[keyName] ?? ""),
        maxLines: maxLines,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit Node: ${editableJson["id"]}'),
      content: SizedBox(
        width: 600,
        height: 800,
        child: Column(
          children: [
            // Segmented buttons
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: "Config", label: Text("Config")),
                  ButtonSegment(value: "Media", label: Text("Media")),
                  ButtonSegment(value: "Children", label: Text("Children")),
                ],
                selected: {selectedTab},
                onSelectionChanged: (newSelection) {
                  setState(() {
                    selectedTab = newSelection.first;
                  });
                },
              ),
            ),

            // Active tab
            Expanded(
              child: SingleChildScrollView(
                child: _buildActiveTab(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            final saved = StoryNode.fromJson(editableJson);
            widget.onSave(originalId, saved);
          },
          child: const Text("Save"),
        ),
      ],
    );
  }

  Widget _buildActiveTab() {
    switch (selectedTab) {
      case "Media":
        return Column(
          children: [
            _buildTextField(
              keyName: "backgroundMusic",
              label: "Background Music",
            ),
            _buildTextField(
              keyName: "backgroundImage",
              label: "Background Image",
            ),
          ],
        );

      case "Children":
        return _buildChildrenEditor();

      case "Config":
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(
              keyName: "id",
              label: "ID",
              enabled: true,
            ),
            const SizedBox(height: 12),

            // Node type selector
            DropdownButtonFormField<String>(
              initialValue: editableJson["type"],
              decoration: const InputDecoration(
                labelText: "Node Type",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: "plot",
                  child: Text("Plot"),
                ),
                DropdownMenuItem(
                  value: "npc_talk", // aligned with model factory
                  child: Text("NPC Talk"),
                ),
              ],
              onChanged: (newType) {
                if (newType == null) return;
                setState(() {
                  editableJson["type"] = newType;

                  // Reset type-specific fields
                  if (newType == "plot") {
                    editableJson.remove("npcId");
                    editableJson.remove("dialogue");
                    editableJson["plot"] = editableJson["plot"] ?? "";
                  } else if (newType == "npc_talk") {
                    editableJson.remove("plot");
                    editableJson["npcId"] = editableJson["npcId"] ?? "";
                    editableJson["dialogue"] =
                        editableJson["dialogue"] ?? "";
                  }
                });
              },
            ),
            const SizedBox(height: 12),

            if (editableJson["type"] == "plot")
              _buildTextField(
                keyName: "plot",
                label: "Plot",
                maxLines: 4,
              ),

            if (editableJson["type"] == "npc_talk") ...[
              _buildTextField(
                keyName: "npcId",
                label: "NPC ID",
              ),
              _buildTextField(
                keyName: "dialogue",
                label: "Dialogue",
                maxLines: 4,
              ),
            ],
          ],
        );
    }
  }

  Widget _buildChildrenEditor() {
    final children = (editableJson["children"] as List<dynamic>? ?? [])
        .map((c) => c is StoryNodeChild ? c : StoryNodeChild.fromJson(c))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Children: ${children.length}",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            TextButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Add Child"),
              onPressed: () async {
                final newChild = await _showAddChildDialog(context);
                if (newChild != null && mounted) {
                  setState(() {
                    children.add(newChild);
                    editableJson["children"] = children;

                    // Add a default PlotStoryNode if callback is provided
                    widget.onAddChildNode?.call(newChild.id);
                  });
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: children.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final child = children[index];
            return ListTile(
              title: Text(
                child.id,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(child.text),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: "Edit Child Node",
                    onPressed: () async {
                      final editedChild =
                          await _showEditChildDialog(context, child);
                      if (editedChild != null && mounted) {
                        setState(() {
                          children[index] = editedChild;
                          editableJson["children"] = children;
                        });
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.link),
                    tooltip: "Open Child Node",
                    onPressed: () async {
                      final savedNode = StoryNode.fromJson(editableJson);
                      widget.onSave(widget.data.id, savedNode);

                      final childNode = widget.onOpenChildNode != null
                          ? await widget.onOpenChildNode!(child.id)
                          : null;

                      if (childNode != null && mounted) {
                        setState(() {
                          widget.onSave(childNode.id, childNode);
                        });
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    tooltip: "Delete Child Node",
                    onPressed: () {
                      setState(() {
                        children.removeAt(index);
                        editableJson["children"] = children;
                      });
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Future<StoryNodeChild?> _showEditChildDialog(
      BuildContext context, StoryNodeChild child) async {
    final idController = TextEditingController(text: child.id);
    final textController = TextEditingController(text: child.text);

    return showDialog<StoryNodeChild>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Edit Child Node"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: idController,
                decoration: const InputDecoration(
                  labelText: "Child Node ID",
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                decoration: const InputDecoration(
                  labelText: "Child Node Text",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final id = idController.text.trim();
                final text = textController.text.trim();
                if (id.isNotEmpty) {
                  Navigator.pop(ctx, StoryNodeChild(id: id, text: text));
                } else {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text("ID cannot be empty")),
                  );
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Future<StoryNodeChild?> _showAddChildDialog(BuildContext context) async {
    final idController = TextEditingController();
    final textController = TextEditingController();

    return showDialog<StoryNodeChild>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Add Child Node"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: idController,
                decoration: const InputDecoration(
                  labelText: "Child Node ID",
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                decoration: const InputDecoration(
                  labelText: "Child Node Text",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final id = idController.text.trim();
                final text = textController.text.trim();
                if (id.isNotEmpty) {
                  Navigator.pop(ctx, StoryNodeChild(id: id, text: text));
                } else {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text("ID cannot be empty")),
                  );
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }
}
