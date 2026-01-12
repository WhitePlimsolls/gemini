import 'package:flutter/material.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/pages/test_demo/test_view.dart';
import 'package:flyert/pages/test_demo/test_vm.dart';
import 'package:provider/provider.dart';

class FKTestPage extends StatefulWidget {
  const FKTestPage({super.key});

  @override
  State<FKTestPage> createState() => _FKTestPageState();
}

class _FKTestPageState extends State<FKTestPage> {
  late FKTestVM _controller;
  int testValue = 0;
  @override
  void initState() {
    super.initState();
    _controller = FKTestVM();
    _controller.testHandle = (value) {
      testValue += 1;
    };
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
    FKPrint.error('dispose----page');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FKNavigationBar(
        title: const Text('test'),
        rightlist: const ['action'],
        rightAction: (index) {
          _controller.count += 1;
        },
      ),
      body: FKTestView(controller: _controller),
    );
  }
}
