import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_constant.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/pull_to_refresh_notification_wrapper.dart';
import 'package:flyert/pages/airport_hotel/main/view/airport_announcement_view.dart';
import 'package:flyert/pages/airport_hotel/main/view/airport_banner_view.dart';
import 'package:flyert/pages/airport_hotel/main/view/airport_forum_view.dart';
import 'package:flyert/pages/airport_hotel/main/view/airport_read_content_view.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/airport_read_vm.dart';
import 'package:flyert/pages/home/main/view/top_scroll_float_view.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_vm.dart';
import 'package:provider/provider.dart';

class FKAirportReadPage extends StatefulWidget {
  final Function(bool showTop)? onShowTop;
  const FKAirportReadPage({super.key, this.onShowTop});

  @override
  State<FKAirportReadPage> createState() => FKAirportReadPageState();
}

class FKAirportReadPageState extends State<FKAirportReadPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late FKHeaderRefreshController _headerRefreshController;
  late GlobalKey<FKAirportReadContentViewState> _contentKey;

  @override
  void initState() {
    super.initState();
    _headerRefreshController = FKHeaderRefreshController();
    _contentKey = GlobalKey<FKAirportReadContentViewState>();
  }

  @override
  void dispose() {
    _headerRefreshController.dispose();
    super.dispose();
  }

  void refreshCurrentPage() async {
    final vm = context.read<FKTabBarPageVM>();
    if (vm.airportItemStyle == FKTabBarItemStyle.refresh) {
      //inner
      _contentKey.currentState?.refreshCurrentPage();
    } else {
      await vm.scrollToTop(FKTabBarPageType.airport, animated: false);
      await Future.delayed(const Duration(milliseconds: 100));
      _headerRefreshController.showRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final vm = FKAirportReadVM(
      requestDoneCallback: () {
        if (mounted) {
          _headerRefreshController.finishRefresh();
        }
      },
    );
    vm.startNetWorking();
    return ChangeNotifierProvider(
      create: (ctx) {
        return vm;
      },
      child: _buildContentView(vm),
    );
  }

  Widget _buildContentView(FKAirportReadVM vm) {
    final tabVM = context.read<FKTabBarPageVM>();
    Widget view = ExtendedNestedScrollView(
        key: tabVM.airportScrollKey,
        headerSliverBuilder: (ctx, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: FKHeaderRefreshContainer(
                  controller: _headerRefreshController),
            ),
            const SliverToBoxAdapter(
              child: FKAirpotBannerView(),
            ),
            const SliverToBoxAdapter(
              child: FKAirportForumView(),
            ),
            const SliverToBoxAdapter(
              child: FKAirportAnnouncementView(),
            ),
          ];
        },
        onlyOneScrollInBody: true,
        body: FKAirportReadContentView(
          key: _contentKey,
          fid: '${FkConstant.hotelFid}_${FkConstant.airportFid}',
        ));

    view = FKTopScrollFloatView(
      type: FKTabBarPageType.airport,
      child: view,
      onTopScroll: (showTop) {
        widget.onShowTop?.call(showTop);
      },
    );
    // view = FKHeaderRefreshNotification(
    //   controller: _headerRefreshController,
    //   onRefresh: () async {
    //     if (mounted) {
    //       vm.startNetWorking();
    //     }
    //     return false;
    //   },
    //   child: view,
    // );
    return view;
  }
}
