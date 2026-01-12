import 'package:flutter/material.dart';

class FKLoginPage extends StatefulWidget {
  const FKLoginPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _FKLoginPageState();
  }
}

class _FKLoginPageState extends State<FKLoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text('login'),
      ),
      body: const Center(
        child: Text('login'),
      ),
    );
  }
}
