import 'package:flutter/material.dart';
import 'package:jbgame_config_editor/layout.dart';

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
      debugShowCheckedModeBanner: false,
      home: const Layout(),
    );
  }
}
