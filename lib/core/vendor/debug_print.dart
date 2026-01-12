import 'package:flutter/foundation.dart';
// import 'package:intl/intl.dart';

// 定义打印级别枚举
enum PrintLevel {
  debug,
  info,
  warning,
  error,
}

// 定义 ANSI 颜色代码
const String reset = '\x1B[0m';
const String black = '\x1B[30m';
const String red = '\x1B[31m';
const String green = '\x1B[32m';
const String yellow = '\x1B[33m';
const String blue = '\x1B[34m';

///洋红
const String magenta = '\x1B[35m';

///蓝绿
const String cyan = '\x1B[36m';
const String white = '\x1B[37m';

// 自定义 Print 工具类
class FKPrint {
  FKPrint._();
  // 控制打印开关
  static bool _isPrintEnabled = kDebugMode;

  // 设置打印开关
  static void setPrintEnabled(bool enabled) {
    _isPrintEnabled = enabled;
  }

  // 格式化打印信息
  static String _formatMessage(PrintLevel level, String message) {
    // final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    String color;
    switch (level) {
      case PrintLevel.debug:
        color = white;
        break;
      case PrintLevel.info:
        color = green;
        break;
      case PrintLevel.warning:
        color = yellow;
        break;
      case PrintLevel.error:
        color = red;
        break;
    }
    // return '$color[${level.name.toUpperCase()}] $timestamp: $message$reset';
    return '$color[${level.name.toUpperCase()}]: $message$reset';
  }

  // 打印不同级别的信息
  static void debug(String message) {
    _printMessage(PrintLevel.debug, message);
  }

  static void info(String message) {
    _printMessage(PrintLevel.info, message);
  }

  static void warning(String message) {
    _printMessage(PrintLevel.warning, message);
  }

  static void error(String message) {
    _printMessage(PrintLevel.error, message);
  }

  // 内部打印方法
  static void _printMessage(PrintLevel level, String message) {
    if (_isPrintEnabled) {
      final formattedMessage = _formatMessage(level, message);
      debugPrintThrottled(formattedMessage);
    }
  }
}
