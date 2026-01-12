import 'package:flutter/foundation.dart';

class FKCommonWebViewVM extends ChangeNotifier {
  int _progress = 0;
  int get progress => _progress;

  set progress(int value) {
    if (_progress == value) return;
    _progress = value;
    notifyListeners();
  }

  String _title = '';
  String get title => _title;
  set title(String value) {
    // if (_title.isNotEmpty) {
    //   return;
    // }
    if (_title == value) {
      return;
    }
    _title = value;
    notifyListeners();
  }
}
