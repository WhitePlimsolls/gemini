import 'package:flutter/material.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_page.dart';

abstract class FKRoutePath {
  FKRoutePath._();

  static const String tabBar = '/';

  // static const String home = '/home';
  // static const String airportHotel = '/airportHotel';
  // static const String creditcard = '/creditcard';
  // static const String profile = '/profile';
}

class FKRoute {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case FKRoutePath.tabBar:
        return _pageRoute(const FKTabBarPage(), settings: settings);
    }
    return _pageRoute(Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
        ),
        body: Center(
          child: Text('No route defined for ${settings.name}'),
        )));
  }

  static MaterialPageRoute<dynamic> _pageRoute(Widget page,
      {RouteSettings? settings,
      bool? maintainState,
      bool? fullscreenDialog,
      bool? allowSnapshotting}) {
    return MaterialPageRoute(
        builder: (context) {
          return page;
        },
        settings: settings,
        maintainState: maintainState ?? true,
        fullscreenDialog: fullscreenDialog ?? false,
        allowSnapshotting: allowSnapshotting ?? true);
  }
}
