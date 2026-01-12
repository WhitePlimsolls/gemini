import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';

class FKNavigationBar extends StatelessWidget implements PreferredSizeWidget {
  const FKNavigationBar({
    Key? key,
    this.toolbarHeight = FKSize.navigationBarHeight,
    this.title,
    this.leading,
    this.actions,
    this.btnMargin = 6,
    this.leftlist,
    this.rightlist,
    this.leftAction,
    this.rightAction,
    this.scrolledUnderElevation = 0.0,
    this.centerTitle = true,
    this.showNavBack = true,
  }) : super(key: key);

  final Widget? title;
  final double toolbarHeight;
  final Widget? leading;
  final List<Widget>? actions;

  final double btnMargin;
  final List<String>? leftlist;
  final List<String>? rightlist;
  final void Function(int)? leftAction;
  final void Function(int)? rightAction;

  final bool showNavBack;

  final double? scrolledUnderElevation;
  final bool?
      centerTitle; // 标题是否居中显示，默认居中显示，当设置为 false 时，标题会左对齐显示，并且会忽略 leading 和 actions 的宽度，会根据标题的宽度来计算 men

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: showNavBack,
      centerTitle: centerTitle,
      toolbarHeight: toolbarHeight,
      backgroundColor: Colors.white,
      foregroundColor: FKColor.blackColor,
      leading: _leadingWidget(context),
      actions: _rightActions(),
      title: title,
      scrolledUnderElevation: scrolledUnderElevation,
      titleTextStyle: const TextStyle(
          fontSize: FkFont.navigationBarFontSize,
          fontWeight: FkFont.boldFontWeight,
          color: FKColor.blackColor),
    );
  }

  Widget? _leadingWidget(BuildContext context) {
    if (leading != null) {
      return leading;
    }
    if (leftlist?.isNotEmpty ?? false) {
      List<Widget> list = [];
      for (var i = 0; i < leftlist!.length; i++) {
        var padding = EdgeInsets.only(
            left: i == 0 ? FKSize.commonEdge : btnMargin, right: btnMargin);
        list.add(_btnWidgetWithList(
          leftlist![i],
          padding: padding,
          ontap: () {
            leftAction?.call(i);
          },
        ));
      }
      return Row(
        children: list,
      );
    }
    final canpop = ModalRoute.of(context)?.canPop ?? false;
    if (showNavBack && canpop) {
      return _btnWidgetWithList(
        'assets/images/func/nav_back.png',
        padding: EdgeInsets.only(left: 0, right: btnMargin),
        ontap: () {
          FKRouteUtils.pop(context);
          // leftAction?.call(0);
        },
      );
    }
    return null;
  }

  List<Widget>? _rightActions() {
    if (actions?.isNotEmpty ?? false) {
      return actions;
    }
    if (rightlist?.isNotEmpty ?? false) {
      List<Widget> list = [];
      for (var i = 0; i < rightlist!.length; i++) {
        var padding = EdgeInsets.only(
            left: btnMargin,
            right: i == rightlist!.length - 1 ? FKSize.commonEdge : btnMargin);
        list.add(_btnWidgetWithList(rightlist![i], padding: padding, ontap: () {
          rightAction?.call(i);
        }));
      }
      return list;
    }
    return null;
  }

  Widget _btnWidgetWithList(String element,
      {EdgeInsets? padding, GestureTapCallback? ontap}) {
    Widget? child;
    if (element.fkIsAssetPath) {
      child = FKFixedHeightImage(
        imagePath: element,
        fixedHeight: FKSize.commonImgHeight,
      );
    } else {
      child = Text(
        element,
        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: ontap,
      child: Container(
        constraints: const BoxConstraints(
          minWidth: 30.0,
          minHeight: FKSize.navigationBarHeight,
        ),
        padding: padding,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class FKFixedHeightImage extends StatelessWidget {
  final String imagePath;
  final double fixedHeight;
  final BoxFit fit;
  final Color? backgroundColor;
  final Color? imageColor;

  const FKFixedHeightImage({
    super.key,
    required this.imagePath,
    required this.fixedHeight,
    this.fit = BoxFit.contain,
    this.backgroundColor,
    this.imageColor,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          color: backgroundColor,
          height: fixedHeight,
          child: Image.asset(
            imagePath,
            fit: fit,
            height: fixedHeight,
            alignment: Alignment.center,
          ),
        );
      },
    );
  }
}
