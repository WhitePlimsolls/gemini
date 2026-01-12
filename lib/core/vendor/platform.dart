import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';

class FKPlatform {
  FKPlatform._();

  static final bool isOhos = (Platform.operatingSystem == 'ohos');
  static final bool isAndroid = (Platform.operatingSystem == 'android');
  static final bool isiOS = (Platform.operatingSystem == 'ios');
  // static get isOhos1 {
  //   return Platform.operatingSystem == 'ohos';
  // }
}

void lhyDebuger() {
  if (kDebugMode) {
    debugger();
    throw Exception('此处需要适配不同平台');
  }
}

void lhytest() {}
