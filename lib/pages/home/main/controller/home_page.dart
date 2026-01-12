import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_page_key.dart';
import 'package:flyert/core/shared/widgets/base/base_page_state.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/pull_to_refresh_notification_wrapper.dart';
import 'package:flyert/pages/home/main/model/home_tab_config.dart';
import 'package:flyert/pages/home/main/view/home_announcement_view.dart';
import 'package:flyert/pages/home/main/view/home_banner_view.dart';
import 'package:flyert/pages/home/main/view/home_diamond_view.dart';
import 'package:flyert/pages/home/main/view/home_page_content_view.dart';
import 'package:flyert/pages/home/main/view/navbar_search_view.dart';
import 'package:flyert/pages/home/main/view/top_scroll_float_view.dart';
import 'package:flyert/pages/home/main/view_model/home_page_vm.dart';
import 'package:flyert/pages/tab_bar/popup/popup_vm.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_vm.dart';
import 'package:provider/provider.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FKHomePage extends StatefulWidget {
  const FKHomePage({super.key});

  @override
  State<FKHomePage> createState() => FKHomePageState();
}

class FKHomePageState extends FKBasePageState<FKHomePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late FKHeaderRefreshController _headerRefreshController;

  late GlobalKey<FKHomePageContentViewState> _homePageKey;

  @override
  void initState() {
    super.initState();
    _headerRefreshController = FKHeaderRefreshController();
    _homePageKey = GlobalKey<FKHomePageContentViewState>();
  }

  @override
  void dispose() {
    _headerRefreshController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant FKHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    FKPrint.error('didUpdateWidget');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    PrimaryScrollController.of(context);
  }

  void refershCurrentPage() async {
    //刷新数据
    if (!mounted) {
      return;
    }
    final vm = context.read<FKTabBarPageVM>();
    if (vm.homeItemStyle == FKTabBarItemStyle.refresh) {
      //inner
      _homePageKey.currentState?.refreshCurrentPage();
    } else {
      await vm.scrollToTop(FKTabBarPageType.home, animated: false);
      await Future.delayed(const Duration(milliseconds: 100));
      _headerRefreshController.showRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return VisibilityDetector(
        key: const Key(FKPageKey.homePage),
        child: ChangeNotifierProvider(
          create: (context) {
            final vm = FKHomeVM(requestDoneCallback: () {
              if (!mounted) {
                return;
              }
              _headerRefreshController.finishRefresh();
            });
            vm.startNetWorking();
            return vm;
          },
          child: Scaffold(
            appBar: _appBar(),
            body: ColoredBox(
              color: FKColor.whiteColor,
              child: LayoutBuilder(builder: (ctx, constrain) {
                return _getListView(
                    ctx, constrain.maxWidth, constrain.maxHeight);
              }),
            ),
          ),
        ),
        onVisibilityChanged: (VisibilityInfo info) {
          if (info.visibleFraction == 1) {
            _homeVisiable();
          } else {
            // FKPrint.debug('home-page is disappeared');
          }
        });
  }

  void _homeVisiable() {
    //获取状态
    context.read<FKPopupVM>().getAppVersionsInfo();
  }

  PreferredSizeWidget _appBar() {
    return const FKNavigationBar(title: FKHomeNavBarSearchView());
  }

  Widget _getListView(BuildContext ctx, double width, double height) {
    final tabVM = context.read<FKTabBarPageVM>();
    Widget view = ExtendedNestedScrollView(
      // controller: _scrollController,
      key: tabVM.homeScrollKey,
      headerSliverBuilder: (ctx, innerBoxIsScrolled) {
        return [
          SliverToBoxAdapter(
            child:
                FKHeaderRefreshContainer(controller: _headerRefreshController),
          ),
          const SliverToBoxAdapter(
            child: FKHomeBannerView(),
          ),
          const SliverToBoxAdapter(
            child: FKHomeDiamondView(),
          ),
          const SliverToBoxAdapter(
            child: FKHomeAnnouncementView(),
          ),
        ];
      },
      onlyOneScrollInBody: true,
      body: Selector<FKHomeVM, FKHomeTabConfigModel?>(
        builder: (_, model, __) {
          if (model == null) {
            return const SizedBox.shrink();
          }
          return FKHomePageContentView(
            key: _homePageKey,
            configModel: model,
            width: width,
            height: height,
          );
        },
        selector: (_, vm) {
          return vm.tabConfigModel;
        },
      ),
    );

    view = FKTopScrollFloatView(
      type: FKTabBarPageType.home,
      child: view,
    );

    // view = FKHeaderRefreshNotification(
    //   controller: _headerRefreshController,
    //   onRefresh: () async {
    //     if (mounted) {
    //       ctx.read<FKHomeVM>().startNetWorking();
    //     }
    //     return false;
    //   },
    //   child: view,
    // );

    return Selector<FKHomeVM, FKNetWorkingStatus>(builder: (ctx, status, __) {
      if (status != FKNetWorkingStatus.successValid) {
        return FKNetworkingLoadingView(status, onErrorPressed: () {
          if (mounted) {
            ctx.read<FKHomeVM>().startNetWorking();
          }
        });
      }
      return view;
    }, selector: (_, vm) {
      return vm.status;
    });
  }
}
