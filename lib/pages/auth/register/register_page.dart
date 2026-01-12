import 'package:flutter/material.dart';

class FKRegisterPage extends StatefulWidget {
  const FKRegisterPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _FKRegisterPageState();
  }
}

class _FKRegisterPageState extends State<FKRegisterPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text('register'),
      ),
      body: const Center(
        child: Text('register'),
      ),
    );
  }
}
