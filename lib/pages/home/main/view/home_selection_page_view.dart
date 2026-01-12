import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/extensions/date_time_extension.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/pull_to_refresh_wrapper.dart';
import 'package:flyert/pages/detail/thread_article/controller/thread_detail_page.dart';
import 'package:flyert/pages/home/main/model/home_selection_topic_model.dart';
import 'package:flyert/pages/home/main/view/home_waterfall_cell.dart';
import 'package:flyert/pages/home/main/view_model/home_selection_vm.dart';
import 'package:provider/provider.dart';

class FKHomeSelectionPageView extends StatefulWidget {
  const FKHomeSelectionPageView({super.key});

  @override
  State<FKHomeSelectionPageView> createState() =>
      FKHomeSelectionPageViewState();
}

class FKHomeSelectionPageViewState extends State<FKHomeSelectionPageView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late FKRefreshController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FKRefreshController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void refreshCurrentPage() {
    _controller.beginRefresh();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // final con = PrimaryScrollController.of(context);
    // final scroll = Scrollable.of(context);
    // scroll.position.addListener(() {
    //   FKPrint.error(
    //       'child当前滚动位置首页精选: ${scroll.position.pixels} -${identityHashCode(scroll)}');
    // });

    return ChangeNotifierProvider(
      create: (_) {
        final vm = FKHomeSelectionVM();
        vm.startNetWorking();
        return vm;
      },
      child: ColoredBox(
        color: FKColor.grayForeBgColor,
        child: Selector<FKHomeSelectionVM, FKNetWorkingStatus>(
            builder: (ctx, status, __) {
          if (status != FKNetWorkingStatus.successValid &&
              ctx.read<FKHomeSelectionVM>().dataList.fkIsEmpty()) {
            return FKNetworkingLoadingView(
              status,
              topPercent: 0.1,
            );
          }
          return _buildContentView(ctx);
        }, selector: (_, vm) {
          return vm.status;
        }),
      ),
    );
  }

  Widget _buildContentView(BuildContext ctx) {
    var vm = ctx.read<FKHomeSelectionVM>();
    _controller.endloadingWithStatus(vm.status);
    var dataList = vm.dataList;
    Widget view;
    const crossAxisCount = 2;
    const edge = 10.0;
    const itemMargin = 5.0;
    double itemWidth = (ScreenUtil().screenWidth -
            edge * 2 -
            itemMargin * (crossAxisCount - 1)) /
        crossAxisCount;
    view = MasonryGridView.builder(
        key: const PageStorageKey('FKHomeSelectionPageViewList'),
        dragStartBehavior: DragStartBehavior.down,
        cacheExtent: 50,
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(edge),
        gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
        ),
        mainAxisSpacing: itemMargin,
        crossAxisSpacing: itemMargin,
        itemCount: dataList.length,
        itemBuilder: (BuildContext context, int index) {
          return _buildItem(dataList.elementAtOrNull(index), itemWidth);
        });
    view = FKRefresher(
      controller: _controller,
      onLoading: () async {
        if (!mounted) {
          return;
        }
        vm.loadNextPage();
      },
      enablePullUp: true,
      enablePullDown: true,
      onRefresh: () {
        if (!mounted) {
          return;
        }
        vm.startNetWorking();
      },
      child: view,
    );
    return view;
  }

  Widget _buildItem(dynamic item, double itemWidth) {
    Widget? view;

    if (item is FKHomeSelectionTopicModel) {
      view = _buildTopicItem(item);
      return GestureDetector(
        onTap: () {},
        child: view,
      );
    }
    if (item is FKThreadModel) {
      view = fkHomeWaterfallCell(item: item, itemWidth: itemWidth);
      return GestureDetector(
        onTap: () {
          FKRouteUtils.push(context, FKThreadDetailPage(tid: item.tid ?? 0));
        },
        child: view,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildTopicItem(FKHomeSelectionTopicModel item) {
    final date = FKEXDateTime.fromSecondsSinceEpoch(item.dailydate);
    String path = 'assets/images/home/home_dailybefore.png';
    String title = '往期精选';
    if (date.isToday()) {
      path = 'assets/images/home/home_dailytoday.png';
      title = '今日精选';
    }
    Widget view = Stack(
      alignment: Alignment.center,
      children: [
        Image.asset(
          path,
          fit: BoxFit.cover,
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                Text(
                  '${date.day} ${date.monthEnAbbr()}',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FkFont.normalFontWeight,
                      color: FKColor.whiteColor),
                ),
                const SizedBox(
                  height: 3,
                ),
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FkFont.boldFontWeight,
                      color: FKColor.whiteColor),
                ),
              ],
            ),
            Positioned(
                left: -10,
                top: -5,
                child: Image.asset(
                  'assets/images/home/home_timeleft.png',
                  width: 12,
                  height: 11,
                )),
            Positioned(
                right: -10,
                bottom: -5,
                child: Image.asset(
                  'assets/images/home/home_timeright.png',
                  width: 12,
                  height: 11,
                )),
          ],
        )
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: FKColor.whiteColor,
        borderRadius: BorderRadius.all(
          Radius.circular(4),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE2E2E2),
            spreadRadius: 3,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: view,
    );
  }
}
