import 'package:flutter/material.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_page_key.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_page_state.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_button.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/page_tab_bar.dart';
import 'package:flyert/pages/creditcard/main/view/creditcard_read_view.dart';
import 'package:flyert/pages/search/main/controller/main_search_page.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FKCreditcardPage extends StatefulWidget {
  const FKCreditcardPage({super.key});

  @override
  State<FKCreditcardPage> createState() {
    return FKCreditcardPageState();
  }
}

class FKCreditcardPageState extends FKBasePageState<FKCreditcardPage>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  @override
  bool get wantKeepAlive => true;

  late TabController _tabController;
  late List<String> _subTitles;
  late List<Widget> _pages;

  late GlobalKey<FKCredictcardReadViewState> _readKey;

  @override
  void initState() {
    super.initState();
    _initConfig();
  }

  @override
  void dispose() {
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
        key: const Key(FKPageKey.creditCardPage),
        child: _pageContent(),
        onVisibilityChanged: (VisibilityInfo info) {
          if (info.visibleFraction == 1) {
            FKPrint.debug('credit card-page is  appeared');
          } else {
            FKPrint.debug('credit card-page is  disappeared');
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
                tabBarHeight: FKSize.navigationBarHeight,
                tabTitles: _subTitles,
                showIndicator: true,
                isScrollable: false,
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

  void _initConfig() {
    List<String> titleList = [];
    List<Widget> pages = [];

    _readKey = GlobalKey<FKCredictcardReadViewState>();
    titleList.add('读帖');
    pages.add(FKCredictcardReadView(
      key: _readKey,
    ));

    _subTitles = titleList;
    _pages = pages;
    _tabController = TabController(length: pages.length, vsync: this);
  }
}
