import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';

class FKPageTabBar extends StatelessWidget {
  final TabController? tabController;
  final void Function(int)? onTap;
  final List<String> tabTitles;
  final double? tabBarWidth;
  final double tabBarHeight;
  final double labelMargin;
  final double edgeMargin;
  final Color? backgroundColor;
  final Alignment? alignment;
  final bool? showIndicator;

  final bool isScrollable;
  final TabAlignment? tabAlignment;
  final EdgeInsets? labelPadding;

  final double selectedFontSize;
  final double normalFontSize;
  final FontWeight selectedFontWeight;
  final FontWeight normalFontWeight;
  final Color selectedFontColor;
  final Color normalFontColor;

  const FKPageTabBar({
    super.key,
    required this.tabTitles,
    required this.tabController,
    this.onTap,
    this.tabBarWidth,
    this.alignment,
    this.showIndicator,
    this.backgroundColor = FKColor.whiteColor,
    this.tabBarHeight = FKSize.pageTabBarHeight,
    this.labelMargin = FKSize.pageTabBarLabelMargin,
    this.edgeMargin = FKSize.commonEdge,
    this.selectedFontSize = 22,
    this.selectedFontColor = FKColor.blackColor,
    this.selectedFontWeight = FkFont.boldFontWeight,
    this.normalFontSize = 18,
    this.normalFontWeight = FkFont.normalFontWeight,
    this.normalFontColor = FKColor.blackColor,
    this.isScrollable = true,
    this.tabAlignment,
    this.labelPadding,
  });

  @override
  Widget build(BuildContext context) {
    Widget view = TabBar(
      isScrollable: isScrollable,
      tabAlignment:
          tabAlignment ?? (isScrollable ? TabAlignment.start : tabAlignment),
      controller: tabController,
      onTap: onTap,
      tabs: _buildTabs(),
      padding: EdgeInsets.zero,
      labelPadding: labelPadding ?? EdgeInsets.zero,
      dividerColor: Colors.blue,
      dividerHeight: 0,
      indicatorColor: Colors.transparent,
      indicatorWeight: 0,
      indicator: showIndicator == true
          ? const FixedUnderlineTabIndicator(
              width: 6,
              borderSide: BorderSide(width: 4, color: FKColor.blueColor),
              radius: 2)
          : const BoxDecoration(),
      labelStyle: TextStyle(
          fontSize: selectedFontSize,
          fontWeight: selectedFontWeight,
          color: selectedFontColor),
      unselectedLabelStyle: TextStyle(
          fontSize: normalFontSize,
          fontWeight: normalFontWeight,
          color: normalFontColor),
    );
    view = Container(
      width: tabBarWidth ?? ScreenUtil().screenWidth,
      height: tabBarHeight,
      color: backgroundColor,
      alignment: alignment,
      child: view,
    );
    return view;
  }

  List<Widget> _buildTabs() {
    List<Widget> list = [];
    for (int index = 0; index < tabTitles.length; index++) {
      double left = index == 0 ? edgeMargin : labelMargin / 2;
      double right =
          index == tabTitles.length - 1 ? edgeMargin : labelMargin / 2;
      Widget view = Tab(
        text: tabTitles[index],
      );
      view = Padding(
        padding: EdgeInsets.only(left: left, right: right),
        child: view,
      );
      list.add(view);
    }
    return list;
  }
}

class FixedUnderlineTabIndicator extends Decoration {
  final double width;
  final BorderSide borderSide;
  final double radius; // 新增圆角参数

  const FixedUnderlineTabIndicator({
    required this.width,
    this.borderSide = const BorderSide(width: 2.0, color: Colors.white),
    this.radius = 0.0, // 默认无圆角
  });

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _FixedUnderlinePainter(this, onChanged);
  }
}

class _FixedUnderlinePainter extends BoxPainter {
  final FixedUnderlineTabIndicator decoration;

  _FixedUnderlinePainter(this.decoration, VoidCallback? onChanged)
      : super(onChanged);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    assert(configuration.size != null);

    // 计算指示器的位置
    final Rect rect = offset & configuration.size!;
    final double indicatorWidth = decoration.width;
    final double indicatorHeight = decoration.borderSide.width;

    // 计算指示器的中心位置
    final double indicatorX = rect.left + rect.width / 2 - indicatorWidth / 2;
    final double indicatorY = rect.bottom - indicatorHeight;

    // 创建圆角矩形
    final RRect indicatorRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(indicatorX, indicatorY, indicatorWidth, indicatorHeight),
      Radius.circular(decoration.radius),
    );

    // 绘制圆角指示器
    canvas.drawRRect(
      indicatorRRect,
      Paint()
        ..color = decoration.borderSide.color
        ..style = PaintingStyle.fill,
    );
  }
}

class FKCustomPageTabBar extends StatefulWidget {
  final TabController tabController;
  final void Function(int)? onTap;
  final List<String> tabTitles;
  final double? tabBarWidth;
  final double tabBarHeight;
  final double labelMargin;
  final double edgeMargin;
  final Color? backgroundColor;
  final Alignment? alignment;
  final bool? showIndicator;

  final bool? isSubTab;

  final double selectedFontSize;
  final double normalFontSize;
  final FontWeight selectedFontWeight;
  final FontWeight normalFontWeight;
  final Color selectedFontColor;
  final Color normalFontColor;
  final EdgeInsetsGeometry? padding;
  const FKCustomPageTabBar({
    super.key,
    required this.tabTitles,
    required this.tabController,
    this.onTap,
    this.tabBarWidth,
    this.alignment,
    this.showIndicator,
    this.backgroundColor = FKColor.whiteColor,
    this.tabBarHeight = FKSize.pageTabBarHeight,
    this.labelMargin = 10,
    this.edgeMargin = FKSize.commonEdge,
    this.selectedFontSize = 14,
    this.selectedFontColor = FKColor.blueColor,
    this.selectedFontWeight = FkFont.boldFontWeight,
    this.normalFontSize = 14,
    this.normalFontWeight = FkFont.normalFontWeight,
    this.normalFontColor = const Color(0xFF696F85),
    this.isSubTab = true,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<FKCustomPageTabBar> createState() => _FKCustomPageTabBarState();
}

class _FKCustomPageTabBarState extends State<FKCustomPageTabBar> {
  @override
  void initState() {
    super.initState();

    widget.tabController.addListener(tabChange);
  }

  @override
  void dispose() {
    widget.tabController.removeListener(tabChange);
    super.dispose();
  }

  void tabChange() {
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {}); // ✅ 在下一帧安全更新
      });
      // setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget view = TabBar(
      tabAlignment: TabAlignment.start,
      controller: widget.tabController,
      onTap: widget.onTap,
      tabs: _buildTabs(),
      isScrollable: true,
      padding: widget.padding,
      labelPadding: EdgeInsets.zero,
      dividerColor: Colors.blue,
      dividerHeight: 0,
      indicatorColor: Colors.transparent,
      indicatorWeight: 0,
      indicator: widget.showIndicator == true
          ? const FixedUnderlineTabIndicator(
              width: 6,
              borderSide: BorderSide(width: 4, color: FKColor.blueColor),
              radius: 2)
          : const BoxDecoration(),
      labelStyle: TextStyle(
          fontSize: widget.selectedFontSize,
          fontWeight: widget.selectedFontWeight,
          color: widget.selectedFontColor),
      unselectedLabelStyle: TextStyle(
          fontSize: widget.normalFontSize,
          fontWeight: widget.normalFontWeight,
          color: widget.normalFontColor),
    );
    view = Container(
      width: widget.tabBarWidth ?? ScreenUtil().screenWidth,
      height: widget.tabBarHeight,
      color: widget.backgroundColor,
      alignment: widget.alignment,
      child: view,
    );
    return view;
  }

  List<Widget> _buildTabs() {
    List<Widget> list = [];

    for (int index = 0; index < widget.tabTitles.length; index++) {
      double left = index == 0 ? widget.edgeMargin : widget.labelMargin / 2;
      double right = index == widget.tabTitles.length - 1
          ? widget.edgeMargin
          : widget.labelMargin / 2;
      Widget view = Tab(
        text: widget.tabTitles[index],
      );
      if (widget.isSubTab ?? false) {
        bool isSelected = index == widget.tabController.index;
        view = Container(
          height: 30,
          decoration: BoxDecoration(
            color:
                isSelected ? const Color(0xFFE8F2FF) : const Color(0xFFF8F9FC),
            borderRadius: BorderRadius.circular(15),
          ),
          clipBehavior: Clip.hardEdge,
          padding: const EdgeInsets.only(left: 16, right: 16),
          child: view,
        );
      }
      view = Padding(
        padding: EdgeInsets.only(left: left, right: right),
        child: Center(
          child: view,
        ),
      );
      list.add(view);
    }
    return list;
  }
}
