import 'package:flutter/material.dart';
import 'package:flyert/core/vendor/debug_print.dart';

class FKTestVM extends ChangeNotifier {
  Function(int? value)? testHandle;

  int _count = 0;
  int get count => _count;
  set count(int value) {
    if (_count == value) {
      return;
    }
    _count = value;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
    FKPrint.error('vm dispose');
  }
}
