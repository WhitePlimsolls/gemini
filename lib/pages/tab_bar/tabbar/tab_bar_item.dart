import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_vm.dart';
import 'package:provider/provider.dart';

enum FKTabBarItemType {
  normal,
  selected,
  refresh,
}

class FKTabBarItemButton extends StatefulWidget {
  const FKTabBarItemButton({
    super.key,
    required this.btnIndex,
    required this.itemWidth,
    required this.itemHeight,
    required this.icon,
    this.label = '',
    this.selectedIcon,
    this.initType = FKTabBarItemType.normal,
    this.imgWH,
    this.onTap,
  });

  final int btnIndex;
  final double itemWidth;
  final double itemHeight;
  final String icon;

  final String? label;
  final String? selectedIcon;
  final FKTabBarItemType? initType;
  final double? imgWH;

  final GestureTapCallback? onTap;

  @override
  State<FKTabBarItemButton> createState() => _FKTabBarItemButtonState();
}

class _FKTabBarItemButtonState extends State<FKTabBarItemButton> {
  final String _refreshPath = 'assets/images/tab_bar/tabbar_refresh.png';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      child: Container(
        alignment: Alignment.center,
        width: widget.itemWidth,
        height: widget.itemHeight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _getWidgetList(),
        ),
      ),
      onTap: () {
        widget.onTap?.call();
      },
    );
  }

  List<Widget> _getWidgetList() {
    List<Widget> list = [];
    list.add(_imageWidget());
    if (widget.label != null && widget.label?.isEmpty == false) {
      list.add(SizedBox(
        height: 2.r,
      ));
      list.add(_textWidget(widget.label ?? ''));
    }
    return list;
  }

  Widget _imageWidget() {
    if (widget.btnIndex < 0) {
      var path = widget.icon;
      return Image.asset(
        path,
        width: widget.imgWH ?? FKSize.commonImgHeight,
        height: widget.imgWH ?? FKSize.commonImgHeight,
      );
    }

    return Selector<FKTabBarPageVM, int>(
      builder: (ctx, selectedIndex, _) {
        return Selector<FKTabBarPageVM, FKTabBarItemStyle>(
            builder: (ctx, style, _) {
          return _buildImage(selectedIndex, style);
        }, selector: (ctx, vm) {
          if (selectedIndex == 0) {
            return vm.homeItemStyle;
          } else if (selectedIndex == 1) {
            return vm.airportItemStyle;
          } else if (selectedIndex == 2) {
            return vm.credictItemStyle;
          } else if (selectedIndex == 3) {
            return vm.profileItemStyle;
          }
          return FKTabBarItemStyle.idle;
        });
      },
      selector: (ctx, vm) {
        return vm.currentIndex;
      },
    );
  }

  Widget _buildImage(int selectedIndex, FKTabBarItemStyle style) {
    String? imagePath;

    if (selectedIndex == widget.btnIndex) {
      if (style == FKTabBarItemStyle.refresh) {
        imagePath = _refreshPath;
      } else if (style == FKTabBarItemStyle.birthday) {
        //birthday
      } else {
        imagePath = widget.selectedIcon;
      }
    } else {
      imagePath = widget.icon;
    }

    imagePath ??= widget.icon;

    return Image.asset(
      imagePath,
      width: widget.imgWH ?? FKSize.commonImgHeight,
      height: widget.imgWH ?? FKSize.commonImgHeight,
    );
  }

  Widget _textWidget(String label) {
    return Text(
      label,
      style: TextStyle(
          color: FKColor.blackColor,
          fontSize: 11.sp,
          fontWeight: FkFont.normalFontWeight),
    );
  }
}
