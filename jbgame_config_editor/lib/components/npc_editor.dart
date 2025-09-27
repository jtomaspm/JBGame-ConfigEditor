import 'package:flutter/material.dart';
import '../models/npc/npc.dart';

class NpcEditor extends StatefulWidget {
  final Npc npc;
  final Function(Npc) onSave;

  const NpcEditor({super.key, required this.npc, required this.onSave});

  @override
  State<NpcEditor> createState() => _NpcEditorState();
}

class _NpcEditorState extends State<NpcEditor> {
  late Npc editableNpc;

  @override
  void initState() {
    super.initState();
    editableNpc = widget.npc;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit NPC: ${editableNpc.name}'),
      content: SizedBox(
        width: 400,
        height: 500,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildTextField(
                label: "ID",
                initialValue: editableNpc.id,
                onChanged: (val) => setState(
                  () => editableNpc = editableNpc.copyWith(id: val),
                ),
              ),
              _buildTextField(
                label: "Name",
                initialValue: editableNpc.name,
                onChanged: (val) => setState(
                  () => editableNpc = editableNpc.copyWith(name: val),
                ),
              ),
              _buildTextField(
                label: "Description",
                initialValue: editableNpc.description ?? "",
                maxLines: 3,
                onChanged: (val) => setState(
                  () => editableNpc = editableNpc.copyWith(description: val),
                ),
              ),
              _buildImagesEditor(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), // cancel
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () => {
            widget.onSave(editableNpc),
            Navigator.pop(context),
          },
          child: const Text("Save"),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String initialValue,
    required ValueChanged<String> onChanged,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        initialValue: initialValue,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildImagesEditor() {
    final images = Map<String, String>.from(editableNpc.images);

    return ExpansionTile(
      title: Text("Images [${images.length}]"),
      children: [
        Column(
          children: images.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: entry.key,
                      decoration: const InputDecoration(
                        labelText: "Label",
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (val) {
                        setState(() {
                          final newImages = Map<String, String>.from(images);
                          final value = newImages.remove(entry.key)!;
                          newImages[val] = value;
                          editableNpc = editableNpc.copyWith(images: newImages);
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: entry.value,
                      decoration: const InputDecoration(
                        labelText: "Filename",
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (val) {
                        setState(() {
                          final newImages = Map<String, String>.from(images);
                          newImages[entry.key] = val;
                          editableNpc = editableNpc.copyWith(images: newImages);
                        });
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        final newImages = Map<String, String>.from(images)
                          ..remove(entry.key);
                        editableNpc = editableNpc.copyWith(images: newImages);
                      });
                    },
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        TextButton.icon(
          icon: const Icon(Icons.add),
          label: const Text("Add Image"),
          onPressed: () {
            setState(() {
              final newImages = Map<String, String>.from(images);
              newImages["new"] = "default.png";
              editableNpc = editableNpc.copyWith(images: newImages);
            });
          },
        ),
      ],
    );
  }
}
