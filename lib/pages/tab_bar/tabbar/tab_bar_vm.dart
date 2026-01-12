import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/vendor/debug_print.dart';

enum FKTabBarPageType {
  home,
  airport,
  credict,
  profile,
}

enum FKTabBarItemStyle {
  idle,
  refresh,
  birthday,
}

class FKTabBarPageVM extends ChangeNotifier {
  GlobalKey<ExtendedNestedScrollViewState> homeScrollKey =
      GlobalKey<ExtendedNestedScrollViewState>();
  GlobalKey<ExtendedNestedScrollViewState> airportScrollKey =
      GlobalKey<ExtendedNestedScrollViewState>();
  GlobalKey<ExtendedNestedScrollViewState> credictScrollKey =
      GlobalKey<ExtendedNestedScrollViewState>();

  late int _currentIndex;
  int get currentIndex => _currentIndex;
  set currentIndex(int value) {
    if (_currentIndex == value) {
      return;
    }
    _currentIndex = value;
    notifyListeners();
  }

  FKTabBarItemStyle _homeItemStyle = FKTabBarItemStyle.idle;
  FKTabBarItemStyle get homeItemStyle => _homeItemStyle;
  set homeItemStyle(FKTabBarItemStyle value) {
    if (_homeItemStyle == value) {
      return;
    }
    _homeItemStyle = value;
    notifyListeners();
  }

  FKTabBarItemStyle _airportItemStyle = FKTabBarItemStyle.idle;
  FKTabBarItemStyle get airportItemStyle => _airportItemStyle;
  set airportItemStyle(FKTabBarItemStyle value) {
    if (_airportItemStyle == value) {
      return;
    }
    _airportItemStyle = value;
    notifyListeners();
  }

  FKTabBarItemStyle _credictItemStyle = FKTabBarItemStyle.idle;
  FKTabBarItemStyle get credictItemStyle => _credictItemStyle;
  set credictItemStyle(FKTabBarItemStyle value) {
    if (_credictItemStyle == value) {
      return;
    }
    _credictItemStyle = value;
    notifyListeners();
  }

  FKTabBarItemStyle _profileItemStyle = FKTabBarItemStyle.idle;
  FKTabBarItemStyle get profileItemStyle => _profileItemStyle;
  set profileItemStyle(FKTabBarItemStyle value) {
    if (_profileItemStyle == value) {
      return;
    }
    _profileItemStyle = value;
    notifyListeners();
  }

  final int initIndex;
  FKTabBarPageVM({this.initIndex = 0}) {
    _currentIndex = initIndex;
  }

  //滚动到顶部 默认outer=true
  Future<void> scrollToTop(FKTabBarPageType type,
      {bool outer = true, bool animated = true}) async {
    GlobalKey<ExtendedNestedScrollViewState>? key;
    switch (type) {
      case FKTabBarPageType.home:
        key = homeScrollKey;
        break;
      case FKTabBarPageType.airport:
        key = airportScrollKey;
        break;
      case FKTabBarPageType.credict:
        key = credictScrollKey;
        break;
      default:
    }
    if (key == null) {
      return;
    }
    await _scrollToTop(key, outer: outer, animated: animated);
  }

  Future<void> _scrollToTop(GlobalKey<ExtendedNestedScrollViewState> key,
      {bool outer = true, bool animated = true}) async {
    final state = key.currentState;
    if (state == null) {
      return;
    }
    if (outer) {
      state.outerController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeIn,
      );
    } else {
      // FKPrint.error(
      //     'state.innerPositions -${state.innerController.positions.length} -${state.innerPositions}');
      FKPrint.error('innerController -${state.innerController}');
      FKPrint.error(
          'innerController.innerPositions -${state.innerController.positions}');
      FKPrint.error('state.innerPositions -${state.innerPositions}');

      if (animated) {
        await state.innerController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeIn,
        );
      } else {
        //sorry i do not know why do not use jump
        // state.innerController.jumpTo(0);
        await state.innerController.animateTo(
          0.0,
          duration: const Duration(microseconds: 1),
          curve: Curves.easeIn,
        );
      }
    }
  }
}
