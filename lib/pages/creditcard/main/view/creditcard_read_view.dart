import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_constant.dart';
import 'package:flyert/core/wrappers/pull_to_refresh_notification_wrapper.dart';
import 'package:flyert/pages/airport_hotel/main/view/airport_read_content_view.dart';
import 'package:flyert/pages/creditcard/main/view/creditcard_announcement_view.dart';
import 'package:flyert/pages/creditcard/main/view/creditcard_banner_view.dart';
import 'package:flyert/pages/creditcard/main/view/creditcard_favforum_view.dart';
import 'package:flyert/pages/creditcard/main/view_model/creditcart_read_vm.dart';
import 'package:flyert/pages/home/main/view/top_scroll_float_view.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_vm.dart';
import 'package:provider/provider.dart';

class FKCredictcardReadView extends StatefulWidget {
  const FKCredictcardReadView({super.key});

  @override
  State<FKCredictcardReadView> createState() => FKCredictcardReadViewState();
}

class FKCredictcardReadViewState extends State<FKCredictcardReadView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late FKHeaderRefreshController _headerRefreshController;
  late GlobalKey<FKAirportReadContentViewState> _contentKey;
  @override
  void initState() {
    super.initState();
    _contentKey = GlobalKey<FKAirportReadContentViewState>();
    _headerRefreshController = FKHeaderRefreshController();
  }

  @override
  void dispose() {
    _headerRefreshController.dispose();
    super.dispose();
  }

  void refreshCurrentPage() async {
    final vm = context.read<FKTabBarPageVM>();
    if (vm.credictItemStyle == FKTabBarItemStyle.refresh) {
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
    final vm = FKCreditcardReadVM(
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

  Widget _buildContentView(FKCreditcardReadVM vm) {
    final tabBarVM = context.read<FKTabBarPageVM>();
    Widget view = ExtendedNestedScrollView(
        key: tabBarVM.credictScrollKey,
        headerSliverBuilder: (ctx, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: FKHeaderRefreshContainer(
                  controller: _headerRefreshController),
            ),
            const SliverToBoxAdapter(
              child: FKCreditcardReadBannerView(),
            ),
            const SliverToBoxAdapter(
              child: FKCreditcardFavForumView(),
            ),
            const SliverToBoxAdapter(
              child: FKCreditcardAnnouncementView(),
            ),
          ];
        },
        onlyOneScrollInBody: true,
        body: FKAirportReadContentView(
          key: _contentKey,
          fid: '${FkConstant.cardFid}',
        ));
    view = FKTopScrollFloatView(
      type: FKTabBarPageType.credict,
      child: view,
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
