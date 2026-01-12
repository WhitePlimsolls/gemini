import 'package:flutter/material.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class FKRefresher extends StatelessWidget {
  const FKRefresher(
      {super.key,
      required this.controller,
      this.child,
      this.enablePullDown = false,
      this.enablePullUp = false,
      this.onRefresh,
      this.onLoading});

  final FKRefreshController controller;
  final Widget? child;

  final bool enablePullDown;
  final bool enablePullUp;
  final VoidCallback? onRefresh;
  final VoidCallback? onLoading;

  // this.header,
  // this.footer,
  // this.enableTwoLevel: false,
  // this.onTwoLevel,

  // this.dragStartBehavior,
  // this.primary,
  // this.cacheExtent,
  // this.semanticChildCount,
  // this.reverse,
  // this.physics,
  // this.scrollDirection,
  // this.scrollController

  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
      controller: controller,
      enablePullUp: enablePullUp,
      enablePullDown: enablePullDown,
      // header: const ClassicHeader(),
      // header: const WaterDropHeader(),
      header: const MaterialClassicHeader(),

      footer: const ClassicFooter(
        loadingText: '加载中...',
      ),
      onRefresh: onRefresh,
      onLoading: onLoading,
      child: child,
    );
  }
}

class FKRefreshController extends RefreshController {
  void endloadingWithStatus(FKNetWorkingStatus status) {
    if (status == FKNetWorkingStatus.idle ||
        status == FKNetWorkingStatus.loading) {
      return;
    }
    loadComplete();
    refreshCompleted();
  }

  void beginRefresh() {
    if (position != null) {
      requestRefresh(duration: const Duration(microseconds: 1));
    }
  }
}
