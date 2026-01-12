import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/pull_to_refresh_wrapper.dart';
import 'package:flyert/pages/detail/thread_article/controller/thread_detail_page.dart';
import 'package:flyert/pages/home/main/model/home_tab_config.dart';
import 'package:flyert/pages/home/main/view/home_waterfall_cell.dart';
import 'package:flyert/pages/home/main/view_model/home_topic_vm.dart';
import 'package:provider/provider.dart';

class FKHomeTopicPageView extends StatefulWidget {
  final FKHomeTabTopicModel model;

  const FKHomeTopicPageView({super.key, required this.model});

  @override
  State<FKHomeTopicPageView> createState() => FKHomeTopicPageViewState();
}

class FKHomeTopicPageViewState extends State<FKHomeTopicPageView>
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
    // await vm.scrollToTop(FKTabBarPageType.home,
    //       outer: false, animated: false);
    //   await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // final con = PrimaryScrollController.of(context);
    // con.addListener(() {
    //   FKPrint.error(
    //       'child当前滚动位置话题: ${con.position.pixels} -${identityHashCode(con)}');
    // });

    return ChangeNotifierProvider(
      create: (_) {
        final vm = FKHomeTopicVM(ctid: widget.model.ctid ?? 0);
        vm.startNetWorking();
        return vm;
      },
      child: ColoredBox(
        color: FKColor.grayForeBgColor,
        child: Selector<FKHomeTopicVM, FKNetWorkingStatus>(
            builder: (ctx, status, __) {
          if (status != FKNetWorkingStatus.successValid &&
              ctx.read<FKHomeTopicVM>().dataList.fkIsEmpty()) {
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
    var vm = ctx.read<FKHomeTopicVM>();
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
        key: const PageStorageKey('FKHomeTopicPageViewList'),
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
    if (item is FKThreadModel) {
      Widget view = fkHomeWaterfallCell(item: item, itemWidth: itemWidth);
      return GestureDetector(
        onTap: () {
          FKRouteUtils.push(context, FKThreadDetailPage(tid: item.tid ?? 0));
        },
        child: view,
      );
    }
    return const SizedBox.shrink();
  }
}
