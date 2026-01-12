import 'package:flutter/material.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/pages/airport_hotel/main/controller/airport_hotel_page.dart';
import 'package:flyert/pages/creditcard/main/controller/creditcard_page.dart';
import 'package:flyert/pages/home/main/controller/home_page.dart';
import 'package:flyert/pages/profile/main/controller/profile_page.dart';
import 'package:flyert/pages/tab_bar/popup/popup_view.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_vm.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bottom_bar.dart';
import 'package:provider/provider.dart';

class FKTabBarPage extends StatefulWidget {
  const FKTabBarPage({super.key});
  @override
  State<FKTabBarPage> createState() {
    return _FKTabBarPageState();
  }
}

class TabBarItemModel {
  final Widget page;
  final String label;
  final String icon;
  final String activeIcon;
  final String refreshIcon = 'assets/images/tab_bar/tabbar_refresh.png';

  const TabBarItemModel({
    required this.page,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

class _FKTabBarPageState extends State<FKTabBarPage>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;

  late GlobalKey<FKHomePageState> _homeKey;
  late GlobalKey<FKAirportHotelPageState> _airportKey;
  late GlobalKey<FKCreditcardPageState> _credictKey;
  late GlobalKey<FKProfilePageState> _profileKey;

  late List<TabBarItemModel> _tabBarItems;

  // final String _centerImage = 'assets/images/tab_bar/tabbar_post.png';

  @override
  void initState() {
    super.initState();

    _homeKey = GlobalKey<FKHomePageState>();
    _airportKey = GlobalKey<FKAirportHotelPageState>();
    _credictKey = GlobalKey<FKCreditcardPageState>();
    _profileKey = GlobalKey<FKProfilePageState>();

    _tabBarItems = [
      TabBarItemModel(
        page: FKHomePage(
          key: _homeKey,
        ),
        label: '首页',
        icon: 'assets/images/tab_bar/tabbar_home.png',
        activeIcon: 'assets/images/tab_bar/tabbar_home_selected.png',
      ),
      TabBarItemModel(
        page: FKAirportHotelPage(
          key: _airportKey,
        ),
        label: '会员说',
        icon: 'assets/images/tab_bar/tabbar_airporthotel.png',
        activeIcon: 'assets/images/tab_bar/tabbar_airporthotel_selected.png',
      ),
      TabBarItemModel(
        page: FKCreditcardPage(
          key: _credictKey,
        ),
        label: '信用卡',
        icon: 'assets/images/tab_bar/tabbar_creditcard.png',
        activeIcon: 'assets/images/tab_bar/tabbar_creditcard_selected.png',
      ),
      TabBarItemModel(
        page: FKProfilePage(
          key: _profileKey,
        ),
        label: '我的',
        icon: 'assets/images/tab_bar/tabbar_profile.png',
        activeIcon: 'assets/images/tab_bar/tabbar_profile_selected.png',
      ),
    ];

    final vm = context.read<FKTabBarPageVM>();
    _pageController = PageController(initialPage: vm.currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          body: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: _tabBarItems.map((item) => item.page).toList(),
          ),
          bottomNavigationBar: FKTabBottomBar(
            tabLabels: _tabBarItems.map((item) => item.label).toList(),
            tabIcons: _tabBarItems.map((item) => item.icon).toList(),
            tabActiveIcons:
                _tabBarItems.map((item) => item.activeIcon).toList(),
            // centerImage: _centerImage,
            centerAction: () {},
            onItemAction: (value) {
              _onItemAction(value);
            },
          ),
        ),
        const FKPopupView(),
      ],
    );
  }

  void _onItemAction(int index) {
    final vm = context.read<FKTabBarPageVM>();
    if (index == vm.currentIndex) {
      if (index == 0) {
        _homeKey.currentState?.refershCurrentPage();
      } else if (index == 1) {
        _airportKey.currentState?.refershCurrentPage();
      } else if (index == 2) {
        _credictKey.currentState?.refershCurrentPage();
      } else if (index == 3) {
        _profileKey.currentState?.refershCurrentPage();
      }
      return;
    }
    if (_pageController.hasClients) {
      _pageController.jumpToPage(index);
    }
    vm.currentIndex = index;
  }
}
