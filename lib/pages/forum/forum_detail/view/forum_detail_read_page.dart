import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/common_list_cell.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/page_tab_bar.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/sub_sort_page_tab_bar.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/pull_to_refresh_wrapper.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/global_list_sort_vm.dart';
import 'package:flyert/pages/detail/thread_article/controller/thread_detail_page.dart';
import 'package:flyert/pages/forum/forum_detail/vm/forum_detail_read_vm.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_info_model.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';

class FKForumDetailReadPage extends StatefulWidget {
  final FKForumInfoModel forumInfo;
  const FKForumDetailReadPage({super.key, required this.forumInfo});

  @override
  State<FKForumDetailReadPage> createState() => FKForumDetailReadPageState();
}

class FKForumDetailReadPageState extends State<FKForumDetailReadPage>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  @override
  bool get wantKeepAlive => true;

  TabController? _tabController;

  late FKRefreshController _refreshController;

  late FKGlobalListSortVM _sortVM;

  @override
  void initState() {
    super.initState();
    _refreshController = FKRefreshController();
    _sortVM = context.read<FKGlobalListSortVM>();
    _sortVM.addListener(_changeSort);
  }

  @override
  void dispose() {
    _sortVM.removeListener(_changeSort);
    _refreshController.dispose();
    _tabController?.dispose();

    super.dispose();
  }

  void refreshCurrentPage() {
    _refreshController.beginRefresh();
  }

  void _changeSort() {
    if (!mounted) {
      return;
    }
    _refreshController.beginRefresh();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ChangeNotifierProvider(
      create: (ctx) {
        final vm = FKForumDetailReadVM(forumInfo: widget.forumInfo);
        vm.orderby = FKGlobalListSortVM.sortDataForType(_sortVM.sortType).sort;
        FKPrint.error('vm.orderby-${vm.orderby}');
        vm.startNetWorking();
        return vm;
      },
      child: Selector<FKForumDetailReadVM, FKNetWorkingStatus>(
          builder: (ctx, status, _) {
        if (status != FKNetWorkingStatus.successValid &&
            ctx.read<FKForumDetailReadVM>().showList.isEmpty) {
          return FKNetworkingLoadingView(status);
        }
        _refreshController.endloadingWithStatus(status);

        return Selector<FKForumDetailReadVM, int>(builder: (ctx, status, _) {
          return _buildListView(ctx);
        }, selector: (ctx, vm) {
          return vm.refreshTag;
        });
      }, selector: (ctx, vm) {
        return vm.status;
      }),
    );
  }

  Widget _buildListView(BuildContext ctx) {
    final vm = ctx.read<FKForumDetailReadVM>();
    final dataList = vm.showList;

    Widget view = ListView.builder(
      itemBuilder: (ctx, index) {
        final ele = dataList.elementAtOrNull(index);

        if (ele is FKThreadModel) {
          if (ele.isTop == true) {
            return _buildForTop(ele);
          }
          FKListSortType type = FKListSortType.reply;
          final vm = ctx.read<FKForumDetailReadVM>();
          if (vm.orderby == FKGlobalListSortVM.postSort) {
            type = FKListSortType.post;
          }
          return fkCommonListCell(ele, ctx, type);
        } else if (ele is bool) {
          return _buildForFold(vm);
        } else if (ele is List) {
          return _buildForHeader(vm);
        }
        return Container();
      },
      itemCount: dataList.length,
    );
    view = FKRefresher(
      controller: _refreshController,
      enablePullDown: true,
      enablePullUp: true,
      onRefresh: () {
        final vm = ctx.read<FKForumDetailReadVM>();
        vm.orderby = FKGlobalListSortVM.sortDataForType(_sortVM.sortType).sort;
        vm.startNetWorking();
      },
      onLoading: () {
        final vm = ctx.read<FKForumDetailReadVM>();
        vm.loadNextPage();
      },
      child: view,
    );
    return view;
  }

  Widget _buildForHeader(FKForumDetailReadVM vm) {
    final list = vm.forumInfo.subTitles ?? [];
    if (list.length <= 1) {
      return Container();
    }
    _tabController ??= TabController(length: list.length, vsync: this);

    Widget sortHeader = FKSubSortPageTabBar(
      padding: const EdgeInsets.only(right: 105),
      tabController: _tabController!,
      titles: list,
      onTap: (index) async {
        if (!mounted) {
          return;
        }
        FKToast.showLoadingToast(context);
        final res = await vm.changeSlectedd(index);
        FKToast.dismissToast();
        if (res != index) {
          if (mounted) {
            FKToast.showTextToast('数据加载中，请稍候', context: context);
            _tabController?.animateTo(res);
          }
        }
      },
    );

    return Container(
      height: 50,
      color: FKColor.whiteColor,
      child: sortHeader,
    );
  }

  Widget _buildForTop(FKThreadModel thread) {
    final screenW = ScreenUtil().screenWidth;
    final textW = screenW - FKSize.commonEdge * 2 - 16 - 5;
    Widget view;
    if (thread.type == 2) {
      view = Image.asset(
        FKEXString.assetsImagePath('forum_top.png', type: 'forum'),
        width: 16,
        height: 16,
      );
    } else {
      view = Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          color: FKColor.redColor,
        ),
        child: const Center(
          child: Text(
            '顶',
            style: TextStyle(
              color: FKColor.whiteColor,
              fontSize: 10,
              fontWeight: FkFont.normalFontWeight,
            ),
          ),
        ),
      );
    }
    view = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        view,
        const SizedBox(
          width: 5,
        ),
        SizedBox(
          width: textW,
          child: Text(
            thread.subject ?? '',
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
          ),
        )
      ],
    );
    view = Container(
      color: FKColor.whiteColor,
      padding: const EdgeInsets.only(top: 5, bottom: 5),
      child: view,
    );
    return GestureDetector(
      onTap: () {
        final url = thread.url;
        final tid = thread.tid;
        if (url != null && url.isNotEmpty) {
          FKRouteUtils.push(context, FKCommonWebPage(url: url));
        } else if (tid != null && tid > 0) {
          FKRouteUtils.push(context, FKThreadDetailPage(tid: tid));
        }
      },
      child: view,
    );
  }

  Widget _buildForFold(FKForumDetailReadVM vm) {
    bool unFold = vm.unFold;
    String text;
    double angele;
    if (unFold) {
      text = '收起';
      angele = -pi / 2;
    } else {
      text = '更多置顶';
      angele = pi / 2;
    }
    Widget view = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          text,
          style: const TextStyle(
              fontSize: 10,
              color: FKColor.grayColor,
              fontWeight: FontWeight.normal),
        ),
        const SizedBox(
          width: 2,
        ),
        Transform.rotate(
          angle: angele,
          child: Image.asset(
            FKEXString.assetsImagePath('arrow_right.png', type: 'func'),
            width: 12,
            height: 12,
          ),
        )
      ],
    );
    return GestureDetector(
      onTap: () {
        if (!mounted) {
          return;
        }
        vm.changeFold();
      },
      child: Container(
        height: 30,
        padding: const EdgeInsets.only(bottom: 10),
        color: Colors.white,
        child: Center(
          child: view,
        ),
      ),
    );
  }
}
