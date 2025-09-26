import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const ConfigEditorApp());
}

class ConfigEditorApp extends StatelessWidget {
  const ConfigEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Config Editor',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String? resourcesPath;
  List<dynamic> story = [];
  List<dynamic> npcs = [];
  List<dynamic> items = [];
  int currentIndex = 0;

  Future<void> pickResourcesFolder() async {
    final result = await FilePicker.platform.getDirectoryPath();
    if (result != null) {
      setState(() {
        resourcesPath = result;
      });
      await loadAllJsons();
    }
  }

  Future<void> loadAllJsons() async {
    if (resourcesPath == null) return;

    Future<List<dynamic>> loadJson(String filename) async {

      final file = File("$resourcesPath/$filename");
      if (await file.exists()) {
        final contents = await file.readAsString();
        return jsonDecode(contents);
      }
      return [];
    }

    story = await loadJson("Config/story.json");
    npcs = await loadJson("Config/npc.json");
    items = await loadJson("Config/item.json");
    setState(() {});
  }

  Future<void> saveJson(String filename, List<dynamic> data) async {
    if (resourcesPath == null) return;
    final file = File("$resourcesPath/$filename");
    await file.writeAsString(const JsonEncoder.withIndent("  ").convert(data), flush: true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$filename saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeTab(
        resourcesPath: resourcesPath,
        onPickFolder: pickResourcesFolder,
      ),
      JsonEditorTab(
        title: "Story",
        data: story,
        onSave: () => saveJson("Config/story.json", story),
      ),
      JsonEditorTab(
        title: "NPCs",
        data: npcs,
        onSave: () => saveJson("Config/npc.json", npcs),
      ),
      JsonEditorTab(
        title: "Items",
        data: items,
        onSave: () => saveJson("Config/item.json", items),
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
          NavigationDestination(icon: Icon(Icons.inventory), label: "Items"),
        ],
        onDestinationSelected: (index) {
          setState(() => currentIndex = index);
        },
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  final String? resourcesPath;
  final VoidCallback onPickFolder;

  const HomeTab({super.key, this.resourcesPath, required this.onPickFolder});

  @override
  Widget build(BuildContext context) {
    final hasFolder = resourcesPath != null;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                hasFolder ? Icons.folder_open : Icons.folder_off,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                "Config Editor",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 32),

              // Show current folder if selected
              if (hasFolder)
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.folder, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            resourcesPath!,
                            style: const TextStyle(fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text(
                  "No resources folder selected",
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),

              const SizedBox(height: 24),

              // Pick folder button
              ElevatedButton.icon(
                onPressed: onPickFolder,
                icon: const Icon(Icons.folder_open),
                label: const Text("Pick Resources Folder"),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class JsonEditorTab extends StatefulWidget {
  final String title;
  final List<dynamic> data;
  final VoidCallback onSave;

  const JsonEditorTab({
    super.key,
    required this.title,
    required this.data,
    required this.onSave,
  });

  @override
  State<JsonEditorTab> createState() => _JsonEditorTabState();
}

class _JsonEditorTabState extends State<JsonEditorTab> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final filteredData = widget.data.where((item) {
      final map = item as Map<String, dynamic>;
      final id = map['id']?.toString().toLowerCase() ?? "";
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
      body: ListView.builder(
        itemCount: filteredData.length,
        itemBuilder: (context, index) {
          final item = Map<String, dynamic>.from(filteredData[index] as Map);
          return Card(
            margin: const EdgeInsets.all(8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
            child: ExpansionTile(
              title: Text(
                item['id']?.toString() ?? 'Unnamed',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              children: item.entries.map((entry) {
                return _buildFieldEditor(item, entry.key, entry.value);
              }).toList(),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            widget.data.add({"id": "new_${widget.data.length}"});
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFieldEditor(Map<String, dynamic> parent, String key, dynamic value) {
    if (value is String || value is num) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: TextFormField(
          initialValue: value.toString(),
          decoration: InputDecoration(
            labelText: key,
            border: const OutlineInputBorder(),
          ),
          keyboardType: value is num ? TextInputType.number : TextInputType.text,
          onChanged: (val) {
            setState(() {
              parent[key] = value is num ? num.tryParse(val) ?? val : val;
            });
          },
        ),
      );
    } else if (value is bool) {
      return SwitchListTile(
        title: Text(key),
        value: value,
        onChanged: (val) {
          setState(() {
            parent[key] = val;
          });
        },
      );
    } else if (value is List) {
      return ExpansionTile(
        title: Text("$key [${value.length}]"),
        children: [
          Wrap(
            spacing: 6,
            children: value.map((v) {
              return Chip(
                label: Text(v.toString()),
                onDeleted: () {
                  setState(() {
                    value.remove(v);
                  });
                },
              );
            }).toList(),
          ),
          TextButton.icon(
            icon: const Icon(Icons.add),
            label: const Text("Add Item"),
            onPressed: () {
              setState(() {
                value.add("new_item");
              });
            },
          )
        ],
      );
    } else if (value is Map) {
      final mapValue = Map<String, dynamic>.from(value);
      return ExpansionTile(
        title: Text(key),
        children: mapValue.entries.map((e) {
          return _buildFieldEditor(mapValue, e.key, e.value);
        }).toList(),
      );
    } else {
      return ListTile(
        title: Text("$key: $value"),
      );
    }
  }
}

