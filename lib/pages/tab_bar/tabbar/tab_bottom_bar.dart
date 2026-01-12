import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_item.dart';

class FKTabBottomBar extends StatefulWidget {
  const FKTabBottomBar(
      {super.key,
      this.tabLabels,
      this.tabIcons,
      this.tabActiveIcons,
      this.centerImage,
      this.onItemAction,
      this.centerAction});

  final List<String>? tabLabels;
  final List<String>? tabIcons;
  final List<String>? tabActiveIcons;
  final String? centerImage;

  final ValueChanged<int>? onItemAction;
  final VoidCallback? centerAction;

  @override
  State<FKTabBottomBar> createState() => _FKTabBottomBarState();
}

class _FKTabBottomBarState extends State<FKTabBottomBar> {
  final double _edgePadding = 0;
  final double _itemHeight = FKSize.tabBarHeight;
  final List<FKTabBarItemButton> _btnList = [];
  FKTabBarItemButton? _centerItem;

  @override
  void initState() {
    super.initState();
    _initButtonList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<FKTabBarItemButton> list = [];
    if (_btnList.isNotEmpty) {
      list.addAll(_btnList);
    }
    final center = _centerItem;
    if (center != null) {
      if (list.isNotEmpty) {
        list.insert(list.length ~/ 2, center);
      } else {
        list.add(center);
      }
    }
    return BottomAppBar(
        elevation: 3.0,
        padding: EdgeInsets.only(left: _edgePadding, right: _edgePadding),
        height: _itemHeight,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround, children: list));
  }

  _initButtonList() {
    int tabLength = widget.tabLabels?.length ?? 0;
    if (tabLength == 0 ||
        tabLength != widget.tabIcons?.length ||
        tabLength != widget.tabActiveIcons?.length) {
      return;
    }

    final double edgePadding = _edgePadding;
    final double itemHeight = _itemHeight;

    final double itemW =
        (ScreenUtil().screenWidth - edgePadding * 2) / (1.0 + tabLength);
    for (var i = 0; i < tabLength; i++) {
      var item = FKTabBarItemButton(
        btnIndex: i,
        label: widget.tabLabels?[i],
        icon: widget.tabIcons?[i] ?? '',
        selectedIcon: widget.tabActiveIcons?[i],
        itemWidth: itemW,
        itemHeight: itemHeight,
        onTap: () {
          _changeTabIfNeed(i);
        },
      );
      _btnList.add(item);
    }

    if (widget.centerImage != null) {
      final centerItem = FKTabBarItemButton(
        btnIndex: -1,
        icon: widget.centerImage ?? '',
        imgWH: 40.r,
        itemWidth: itemW,
        itemHeight: itemHeight,
        onTap: () {
          _centerAction();
        },
      );
      _centerItem = centerItem;
    }
  }

  void _changeTabIfNeed(int index) {
    widget.onItemAction?.call(index);
  }

  void _centerAction() {
    widget.centerAction?.call();
  }

  FKTabBarItemButton btnWithTapIndex(int index) {
    // int middleIndex = (widget.tabLabels?.length ?? 0) ~/ 2;
    // int btnIndex = index;
    // if (index >= middleIndex) {
    //   btnIndex += 1;
    // }
    // var btn = _btnList[btnIndex];
    return _btnList[index];
  }
}
