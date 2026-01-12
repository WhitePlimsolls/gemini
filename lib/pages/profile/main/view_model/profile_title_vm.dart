import 'package:flutter/material.dart';

class FKProfileTitleVM with ChangeNotifier {
  String title = "";

  void updateProfileTitleWithOffset(double offset) {
    var string = "";
    if (offset > 30) {
      string = "我的";
    }
    if (string != title) {
      title = string;
      notifyListeners();
    }
  }
}
