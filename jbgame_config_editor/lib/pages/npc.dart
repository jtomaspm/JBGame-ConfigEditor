import 'package:flutter/material.dart';

import '../components/config_node.dart';
import '../components/npc_editor.dart';
import '../models/npc/npc.dart';

class NpcPage extends StatefulWidget {
  final String title;
  final Map<String, Npc> data;
  final VoidCallback onSave;

  const NpcPage({
    super.key,
    required this.title,
    required this.data,
    required this.onSave,
  });

  @override
  State<NpcPage> createState() => _NpcPageState();
}

class _NpcPageState extends State<NpcPage> {
  String searchQuery = "";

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
              ? 3
              : constraints.maxWidth > 500
                  ? 2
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
                title: item.name,
                onTap: () async {
                  await showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (_) => NpcEditor(
                      npc: item,
                      onSave: (npc) => () => {
                        widget.data[npc.id] = npc,
                      },
                    ),
                  );
                },
                onDelete: () {
                  setState(() {
                    widget.data.remove(item.id);
                  });
                },
                children: [
                  if (item.description != null)
                    Text(
                      item.description??"",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54),
                    ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            final newId = "npc_${widget.data.length}";
            widget.data[newId] = Npc(
              id: newId,
              name: "New NPC",
              description: null,
              images: {"default": "default.png"},
            );
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
