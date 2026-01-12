import 'package:flutter/material.dart';

class FKPostSuccessPage extends StatefulWidget {
  const FKPostSuccessPage({super.key});

  @override
  State<FKPostSuccessPage> createState() => _FKPostSuccessPageState();
}

class _FKPostSuccessPageState extends State<FKPostSuccessPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text('Post Success'),
      ),
      body: const Center(
        child: Text('Post Success'),
      ),
    );
  }
}
