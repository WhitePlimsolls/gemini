import 'dart:ui';

import 'package:flutter/material.dart';

extension FKColorExtension on Color {
  static Color fkFromHex(String hexColor) {
    final hexCode = hexColor.replaceAll('#', '');
    final intValue = int.parse(hexCode, radix: 16);
    return Color(intValue | 0xFF000000); // 确保alpha通道是完整的
  }
}

class FKColor {
  FKColor._();

  static const Color whiteColor = Color(0xFFFFFFFF);

  //主色蓝色
  static const Color blueColor = Color(0xFF0062E6);
  static const Color blueLinkColor = Color(0xFF0000ee);

  static const Color blackColor = Color(0xFF051039);
  static const Color blackBgColor = Color(0xFF0F1011);

  static const Color grayColor = Color(0xFF959FA9);

  static const Color grayForeBgColor = Color(0xFFF4F5F6);
  // static const Color grayForeBgColor = Color(0xFFF3F4F5);
  // 在任意位置使用（需导入本文件）
  // Color bgColor = Color.fkFromHex('#F4F5F6');

  // 在 FKColor 类中使用（已实现）
  // static const Color grayForeBgColor = Color.fkFromHex('#F4F5F6');
  static const Color placeholderColor = Color(0xFFBFC5CB);
  static const Color graySeperatorColor = Color(0xFFEEF0F2);
  static const Color graySeperatorBgColor = Color(0xFFF2F2F2);

  static const Color desColor = Color(0xFFBEC8D2);

  static const Color redColor = Color(0xFFF5222D);
  static const Color orangeColor = Color(0xFFFF7800);

  static const Color darkBgColor = Color(0xFF292D34);
  static const Color darkForeBgColor = Color(0xFF33373E);
  static const Color darkTextColor = Color(0xFFDBE0E8);
  static const Color darkMaskColor = Color(0xFF02040A);

  static const Color resourceTextColor = Color(0xFFA6AEB7);
  static const Color imgBgColor = Color(0xFFDCDCDC);
  static const Color disableBgColor = Color(0xFFD8DCDF);
}
