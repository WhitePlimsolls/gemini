import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_font.dart';

class FkUITheme {
  static ThemeData buildThemeData() {
    return ThemeData(
      //全局禁用水波纹效果
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,

      primarySwatch: Colors.blue,
      // 建议添加更多主题配置
      useMaterial3: true, // 使用 Material 3
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.light,
      ),
      // 配置文字主题
      fontFamily: FkFont.pingFangTCRegular,
      textTheme: const TextTheme(
        bodyLarge:
            TextStyle(fontSize: 16, fontFamily: FkFont.pingFangTCRegular),
        bodyMedium:
            TextStyle(fontSize: 14, fontFamily: FkFont.pingFangTCRegular),
        bodySmall:
            TextStyle(fontSize: 12, fontFamily: FkFont.pingFangTCRegular),
      ),
      // 配置AppBar主题
      // appBarTheme: const AppBarTheme(
      //   centerTitle: true,
      //   elevation: 0,
      // ),
      // 配置页面过渡主题
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          // lhytest
          // TargetPlatform.ohos: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  // 暗黑主题配置
  static ThemeData buildDarkThemeData() {
    return ThemeData(
      primarySwatch: Colors.blue,
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
    );
  }
}
