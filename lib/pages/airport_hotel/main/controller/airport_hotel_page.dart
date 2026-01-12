import 'package:flutter/material.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_page_key.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_page_state.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_button.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/page_tab_bar.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/pages/airport_hotel/main/view/airport_forum_page.dart';
import 'package:flyert/pages/airport_hotel/main/view/airport_read_page.dart';
import 'package:flyert/pages/search/main/controller/main_search_page.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_vm.dart';
import 'package:provider/provider.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FKAirportHotelPage extends StatefulWidget {
  const FKAirportHotelPage({super.key});

  @override
  State<FKAirportHotelPage> createState() {
    return FKAirportHotelPageState();
  }
}

class FKAirportHotelPageState extends FKBasePageState<FKAirportHotelPage>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  @override
  bool get wantKeepAlive => true;

  late TabController _tabController;
  late List<String> _subTitles;
  late List<Widget> _pages;
  late GlobalKey<FKAirportReadPageState> _readKey;

  bool readShowTop = false;

  @override
  void initState() {
    super.initState();

    _readKey = GlobalKey<FKAirportReadPageState>();
    List<String> titleList = [];
    List<Widget> pages = [];

    titleList.add('读帖');
    pages.add(FKAirportReadPage(
      key: _readKey,
      onShowTop: (showTop) {
        readShowTop = showTop;
        _refreshTabRefreshIfNeed();
      },
    ));

    titleList.add('版块');
    pages.add(const FKAirportForumPage());

    // titleList.add('报告');
    // pages.add(const FKAirportReportPage());

    // titleList.add('优惠攻略');
    // pages.add(const FKAirportDiscountPage());

    _subTitles = titleList;
    _pages = pages;
    _tabController = TabController(length: pages.length, vsync: this);
    _tabController.addListener(_tabDidChange);
  }

  @override
  void dispose() {
    _tabController.removeListener(_tabDidChange);
    _tabController.dispose();
    super.dispose();
  }

  void refershCurrentPage() {
    if (_tabController.indexIsChanging) {
      return;
    }
    if (_tabController.index == 0) {
      _readKey.currentState?.refreshCurrentPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return VisibilityDetector(
        key: const Key(FKPageKey.airportHotelPage),
        child: _pageContent(),
        onVisibilityChanged: (VisibilityInfo info) {
          if (info.visibleFraction == 1) {
            // FKPrint.debug('airport hotel-page is appeared');
          } else {
            // FKPrint.debug('airport hotel-page is disappeared');
          }
        });
  }

  Widget _pageContent() {
    return Scaffold(
        backgroundColor: FKColor.whiteColor,
        body: SafeArea(
          child: Column(
            children: [
              _buildNavBar(),
              _buildTabView(),
            ],
          ),
        ));
  }

  Widget _buildNavBar() {
    return Row(
      children: [
        Expanded(
            child: FKPageTabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.center,
                labelPadding: const EdgeInsets.symmetric(horizontal: 0),
                tabBarHeight: FKSize.navigationBarHeight,
                tabTitles: _subTitles,
                showIndicator: true,
                tabController: _tabController)),
        FKCustomButton(
          imagePath: FKEXString.assetsImagePath('nav_search.png', type: 'func'),
          imageWidth: 24,
          imageHeight: 24,
          padding: const EdgeInsets.only(left: 10, right: FKSize.commonEdge),
          height: FKSize.navigationBarHeight,
          onPressed: () {
            FKRouteUtils.push(context, const FKMainSearchPage());
          },
        )
      ],
    );
  }

  Widget _buildTabView() {
    return Expanded(
        child: TabBarView(
      controller: _tabController,
      children: _pages,
    ));
  }

  void _tabDidChange() {
    if (_tabController.indexIsChanging) {
      return;
    }
    _refreshTabRefreshIfNeed();
  }

  void _refreshTabRefreshIfNeed() {
    bool res = false;
    if (_tabController.index == 0) {
      res = readShowTop;
    }

    final vm = context.read<FKTabBarPageVM>();
    vm.airportItemStyle =
        res ? FKTabBarItemStyle.refresh : FKTabBarItemStyle.idle;
  }
}
