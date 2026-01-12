import 'package:flutter/material.dart';

class FKPostChoicePage extends StatefulWidget {
  const FKPostChoicePage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _FKPostChoicePageState();
  }
}

class _FKPostChoicePageState extends State<FKPostChoicePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('post choice'),
      ),
      body: const Center(
        child: Text('Post Choice',
            style: TextStyle(fontSize: 30, color: Colors.red)),
      ),
    );
  }
}
