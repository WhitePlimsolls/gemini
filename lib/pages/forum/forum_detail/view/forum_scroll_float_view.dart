import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:provider/provider.dart';

class FKForumFloatVM extends ChangeNotifier {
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

class FKForumFloatView extends StatefulWidget {
  final Widget child;
  final Function(bool showTop)? onTopScroll;
  final Function()? onTopAction;

  const FKForumFloatView(
      {super.key, required this.child, this.onTopScroll, this.onTopAction});

  @override
  State<FKForumFloatView> createState() => _FKForumFloatViewState();
}

class _FKForumFloatViewState extends State<FKForumFloatView> {
  @override
  Widget build(BuildContext context) {
    final vm = FKForumFloatVM();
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
                // FKPrint.error(
                // '滚动 depth-$depth, 到底部-${notification.metrics.pixels == notification.metrics.maxScrollExtent} notification.metrics-${notification.metrics.runtimeType}');
                if (depth == 0 && notification.metrics is FixedScrollMetrics) {
                  //outer
                  vm.showTop = notification.metrics.pixels ==
                      notification.metrics.maxScrollExtent;

                  widget.onTopScroll?.call(vm.showTop);
                }
              } else if (notification is ScrollEndNotification) {}
              return false;
            },
            child: widget.child,
          ),
          Positioned(
            bottom: 60,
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
          FKEXString.assetsImagePath('func_list_refresh.png', type: 'func'),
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

    return Selector<FKForumFloatVM, bool>(builder: (ctx, showTop, child) {
      return Visibility(
        visible: showTop,
        child: view,
      );
    }, selector: (ctx, vm) {
      return vm.showTop;
    });
  }

  void _topAction() {
    widget.onTopAction?.call();
  }
}
