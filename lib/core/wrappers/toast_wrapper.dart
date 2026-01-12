import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_styled_toast/flutter_styled_toast.dart';

class FKToast {
  static void dismissToast({showAnim = false}) {
    ToastManager().dismissAll(showAnim: showAnim);
  }

  static showUnsupportedToast(BuildContext context) {
    ScreenUtil().screenWidth;
    // 修改提示文案
    FKToast.showTextToast('unsupported, under development', context: context);
  }

  static showTextToast(String text,
      {required BuildContext context,
      Duration? duration,
      StyledToastPosition? position,
      StyledToastAnimation? animation,
      bool? isIgnoring}) {
    showToast(text,
        context: context,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          color: Colors.white,
          fontSize: 13,
        ),
        textPadding: const EdgeInsets.all(13),
        axis: Axis.horizontal,
        alignment: Alignment.center,
        duration: duration ?? const Duration(seconds: 2),
        position: position ?? StyledToastPosition.center,
        animation: animation ?? StyledToastAnimation.fade,
        reverseAnimation: StyledToastAnimation.fade,
        isIgnoring: isIgnoring ?? true);
  }

  static showLoadingToast(BuildContext context) {
    showToastWidget(_loadingWidget(context),
        context: context,
        axis: Axis.horizontal,
        alignment: Alignment.center,
        duration: const Duration(days: 1),
        position: StyledToastPosition.center,
        animation: StyledToastAnimation.fade,
        isIgnoring: false);
  }

  static Widget _loadingWidget(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: Center(
        child: Container(
            decoration: const BoxDecoration(
              color: Color.fromRGBO(0, 0, 0, 0.6),
              borderRadius: BorderRadius.all(Radius.circular(5)),
            ),
            alignment: Alignment.center,
            width: 70.r,
            height: 70.r,
            child: const CupertinoActivityIndicator(
              color: Colors.white,
              radius: 15.0, // 控制大小
              animating: true,
            )),
      ),
    );
  }
}
