import 'package:flutter/material.dart';
import 'package:flyert/pages/auth/user/user_model.dart';

class FKUserLoginStateVM extends ChangeNotifier {
  UserModel? user;
  bool isLogin = false;

  FKUserLoginStateVM() {
    isLogin = true;
  }

  void updateUserState(bool isLogin) {
    // notifyListeners();
  }
}
