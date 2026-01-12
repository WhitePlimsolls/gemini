import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/pages/detail/thread_article/controller/thread_reply_page.dart';
import 'package:provider/provider.dart';

class FKThreadFloatController extends ChangeNotifier {
  bool _showTop = false;
  bool get showTop => _showTop;
  set showTop(bool value) {
    if (_showTop == value) {
      return;
    }
    _showTop = value;
    notifyListeners();
  }

  int totalPage = 0;
  int _currentPage = 0;
  int get currentPage => _currentPage;
  set currentPage(int value) {
    if (_currentPage == value) {
      return;
    }
    _currentPage = value;
    notifyListeners();
  }
}

class FKThreadDetailFloatView extends StatelessWidget {
  final void Function()? onTopAction;
  final void Function(int? index)? onTapPageSelected;

  final FKThreadFloatController controller;
  const FKThreadDetailFloatView({
    super.key,
    required this.controller,
    this.onTopAction,
    this.onTapPageSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTopBtn(),
        const SizedBox(
          height: 15,
        ),
        _buildPageNumView(context),
      ],
    );
  }

  Widget _buildTopBtn() {
    Widget view = SizedBox(
      width: 50,
      height: 50,
      child: Center(
        child: Image.asset(
          FKEXString.assetsImagePath('func_list_top.png', type: 'func'),
          width: 40,
          height: 40,
        ),
      ),
    );
    view = GestureDetector(
      onTap: () {
        onTopAction?.call();
        // try {
        //   final vm = context.read<FKThreadDetailVM>();
        //   await vm.webController?.scrollToTop();
        // } catch (e) {
        //   FKPrint.error('error-$e');
        // }
      },
      child: view,
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (ctx, child) {
        return Visibility(visible: controller.showTop, child: child ?? view);
      },
      child: view,
    );
  }

  Widget _buildPageNumView(BuildContext ctx) {
    return ListenableBuilder(
        listenable: controller,
        builder: (ctx, _) {
          bool canShow =
              controller.currentPage > 0 && controller.currentPage > 0;

          Widget view = Container(
            width: 45,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.48),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Center(
              child: Text.rich(TextSpan(
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FkFont.normalFontWeight,
                    color: FKColor.whiteColor,
                  ),
                  children: [
                    TextSpan(
                        text: '${controller.currentPage}',
                        style: const TextStyle(
                          fontSize: 15,
                        )),
                    TextSpan(text: '/${controller.totalPage}'),
                  ])),
            ),
          );
          view = GestureDetector(
            onTap: () {
              _showPageDialog(
                ctx,
                controller.totalPage,
                controller.currentPage,
              );
            },
            child: view,
          );

          return Visibility(visible: canShow, child: view);
        });
  }

  void _showPageDialog(BuildContext context, int pages, int selected) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // 允许内容滚动时弹窗高度可调整
      backgroundColor: FKColor.whiteColor, // 透明背景以便显示圆角
      // constraints: const BoxConstraints(maxHeight: 280, minHeight: 100),
      builder: (ctx) {
        return _buildPageChoiceView(ctx, pages, selected);
      },
    ).then((value) {
      if (value == null) {
        return;
      }
      if (value is int) {
        onTapPageSelected?.call(value);
        // tid page
        // final tid = context.read<FKThreadDetailVM>().thread?.tid ?? 0;
        // if (tid > 0 && value > 0) {
        //   FKRouteUtils.push(
        //       context,
        //       FKThreadReplyPage(
        //         tid: tid,
        //         page: value,
        //       ));
        // }
      }
      // FKPrint.error('value-$value - ${value.runtimeType}');
    });
  }

  Widget _buildPageChoiceView(BuildContext ctx, int pages, int selected) {
    final bottomMargin = ScreenUtil().bottomBarHeight;
    final width = ScreenUtil().screenWidth;
    int itemCount = 5;
    final itemW = width / itemCount;
    final totalH = (pages / itemCount).ceil() * itemW + bottomMargin;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 标题栏
        Container(
          decoration: const BoxDecoration(
            color: Color(0xfff6f6f6),
            border: Border(
              bottom: BorderSide(width: 0.5, color: Color(0xFFDCDCDC)),
            ),
          ),
          height: 45,
          child: const Center(
            child: Text(
              '选择分页',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xff666666),
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
        ),
        // 网格内容区域
        SizedBox(
          width: width,
          height: totalH,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const ClampingScrollPhysics(), // 更自然的滚动效果
            padding: EdgeInsets.only(top: 0, bottom: bottomMargin), // 添加内边距
            itemCount: pages,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: itemCount,
              mainAxisSpacing: 0, // 添加垂直间距
              crossAxisSpacing: 0, // 添加水平间距
              childAspectRatio: 1, // 保持单元格为正方形
            ),
            itemBuilder: (ctx, index) {
              int page = index + 1;
              Widget view;
              if (page == selected) {
                view = Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: FKColor.blueColor,
                  ),
                  width: 40,
                  height: 40,
                  child: Center(
                    child: FittedBox(
                      child: Text(
                        '$page', // 从1开始显示
                        style: const TextStyle(
                          fontSize: 20,
                          color: FKColor.whiteColor,
                          fontWeight: FkFont.normalFontWeight,
                        ),
                      ),
                    ),
                  ),
                );
              } else {
                view = Text(
                  '$page', // 从1开始显示
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xff666666),
                    fontWeight: FkFont.normalFontWeight,
                  ),
                );
              }

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Navigator.pop(ctx, page);
                },
                child: SizedBox(
                  child: Center(
                    child: view,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
