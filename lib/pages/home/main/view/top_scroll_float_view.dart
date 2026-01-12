import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_vm.dart';
import 'package:provider/provider.dart';

class FKTopFloatVM extends ChangeNotifier {
  bool _showTop = false;
  bool get showTop => _showTop;
  set showTop(bool value) {
    if (_showTop == value) {
      return;
    }
    _showTop = value;
    notifyListeners();
  }
}

class FKTopScrollFloatView extends StatefulWidget {
  final Widget child;
  final FKTabBarPageType type;
  final Function(bool showTop)? onTopScroll;
  final Function()? onTopAction;

  const FKTopScrollFloatView(
      {super.key,
      required this.child,
      required this.type,
      this.onTopScroll,
      this.onTopAction});

  @override
  State<FKTopScrollFloatView> createState() => _FKTopScrollFloatViewState();
}

class _FKTopScrollFloatViewState extends State<FKTopScrollFloatView> {
  @override
  Widget build(BuildContext context) {
    final vm = FKTopFloatVM();
    return ChangeNotifierProvider(
      create: (ctx) {
        return vm;
      },
      child: Stack(
        children: [
          NotificationListener(
            onNotification: (notification) {
              if (notification is ScrollStartNotification) {
              } else if (notification is ScrollUpdateNotification) {
                final depth = notification.depth;
                if (depth == 0 && notification.metrics is FixedScrollMetrics) {
                  //outer
                  vm.showTop = notification.metrics.pixels ==
                      notification.metrics.maxScrollExtent;

                  //显示 refresh
                  FKTabBarItemStyle style = vm.showTop
                      ? FKTabBarItemStyle.refresh
                      : FKTabBarItemStyle.idle;
                  final tabBarVm = context.read<FKTabBarPageVM>();
                  switch (widget.type) {
                    case FKTabBarPageType.home:
                      tabBarVm.homeItemStyle = style;
                      break;
                    case FKTabBarPageType.airport:
                      // tabBarVm.airportItemStyle = style;
                      break;
                    case FKTabBarPageType.credict:
                      tabBarVm.credictItemStyle = style;
                      break;
                    case FKTabBarPageType.profile:
                      break;
                    default:
                  }
                  widget.onTopScroll?.call(vm.showTop);
                }
              } else if (notification is ScrollEndNotification) {}
              return false;
            },
            child: widget.child,
          ),
          Positioned(
            bottom: 30,
            right: FKSize.commonEdge,
            child: _buildChildView(),
          )
        ],
      ),
    );
  }

  Widget _buildChildView() {
    Widget view = SizedBox(
      width: 50,
      height: 50,
      child: Center(
        child: Image.asset(
          FKEXString.assetsImagePath('func_list_top.png', type: 'func'),
          width: 40,
          height: 40,
        ),
      ),
    );
    view = GestureDetector(
      onTap: () {
        _topAction();
        widget.onTopAction?.call();
      },
      child: view,
    );

    return Selector<FKTopFloatVM, bool>(builder: (ctx, showTop, child) {
      return Visibility(
        visible: showTop,
        child: view,
      );
    }, selector: (ctx, vm) {
      return vm.showTop;
    });
  }

  void _topAction() {
    final vm = context.read<FKTabBarPageVM>();
    vm.scrollToTop(widget.type, outer: true);
  }
}
