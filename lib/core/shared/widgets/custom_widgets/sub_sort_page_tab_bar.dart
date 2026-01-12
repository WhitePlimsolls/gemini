import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/ios_alert.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/page_tab_bar.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/global_list_sort_vm.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_vm.dart';
import 'package:provider/provider.dart';

class FKSubSortImageIndicateVM extends ChangeNotifier {
  bool _isShow = false;
  bool get isShow => _isShow;
  set isShow(bool value) {
    if (_isShow == value) {
      return;
    }
    _isShow = value;
    notifyListeners();
  }
}

class FKSubSortPageTabBar extends StatefulWidget {
  final List<String> titles;
  final TabController tabController;
  final void Function(int)? onTap;
  final EdgeInsetsGeometry? padding;

  const FKSubSortPageTabBar({
    super.key,
    required this.titles,
    required this.tabController,
    this.onTap,
    this.padding,
  });

  @override
  State<FKSubSortPageTabBar> createState() => _FKSubSortPageTabBarState();
}

class _FKSubSortPageTabBarState extends State<FKSubSortPageTabBar> {
  @override
  Widget build(BuildContext context) {
    final vm = FKSubSortImageIndicateVM();
    return ChangeNotifierProvider(
      create: (ctx) {
        return vm;
      },
      child: Stack(
        children: [
          FKCustomPageTabBar(
            tabTitles: widget.titles,
            tabController: widget.tabController,
            onTap: widget.onTap,
            padding: widget.padding,
          ),
          Positioned(
            top: 0,
            right: 0,
            bottom: 0,
            child: Row(
              children: [
                IgnorePointer(
                  child: Image.asset(
                    FKEXString.assetsImagePath('sort_shadow_icon.png',
                        type: 'forum'),
                    height: FKSize.pageTabBarHeight,
                    width: FKSize.pageTabBarHeight / 132 * 216,
                    fit: BoxFit.cover,
                  ),
                ),
                _buildSortBtn(vm),
              ],
            ),
          ),
          //pageTabBarHeight
        ],
      ),
    );
  }

  Widget _buildSortBtn(FKSubSortImageIndicateVM viewModel) {
    Widget view = Container(
      color: FKColor.whiteColor,
      // width: 78 + 16,
      height: FKSize.pageTabBarHeight,
      child: Row(
        children: [
          const SizedBox(
            width: 10,
          ),
          Selector<FKGlobalListSortVM, FKListSortType>(builder: (ctx, type, _) {
            final title = FKGlobalListSortVM.sortDataForType(type).title;
            return Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: FKColor.blackColor,
                fontWeight: FkFont.normalFontWeight,
              ),
            );
          }, selector: (_, vm) {
            return vm.sortType;
          }),
          Selector<FKSubSortImageIndicateVM, bool>(builder: (ctx, isShow, _) {
            Widget view = Image.asset(
              FKEXString.assetsImagePath('triangle_down.png', type: 'func'),
              width: 16,
              height: 16,
              color: FKColor.blueColor,
            );
            if (isShow) {
              return Transform.rotate(
                angle: pi,
                child: view,
              );
            }
            return view;
          }, selector: (_, vm) {
            return vm.isShow;
          }),
          const SizedBox(
            width: FKSize.commonEdge,
          )
        ],
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        viewModel.isShow = true;
        // FKGlobalListSortVM
        showIOSActionSheet(context, titles: [
          FKGlobalListSortVM.replyTitle,
          FKGlobalListSortVM.postTitle,
        ], ontap: (value, cancel) {
          viewModel.isShow = false;
          if (!cancel && value != null) {
            context.read<FKGlobalListSortVM>().changeSortWithTitle(value);
          }
        });
      },
      child: view,
    );
  }
}
