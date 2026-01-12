import 'package:flutter_screenutil/flutter_screenutil.dart';

class FKSize {
  FKSize._();

  static const double navigationBarHeight = 44.0;

  static const double tabBarHeight = 50.0;
  static const double pageTabBarHeight = 44.0;
  static const double pageTabBarLabelMargin = 30.0;

  static const double commonEdge = 16.0;

  static const double commonImgHeight = 24.0;

  static const double adBannerScale = 343.0 / 75.0;

  ///最大320
  static double commonContentWidth() {
    var value = ScreenUtil().screenWidth - commonEdge * 2;
    if (value > 320) {
      return 320;
    }
    return value;
  }
}
