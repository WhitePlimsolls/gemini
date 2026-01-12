import 'dart:math';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_string.dart';
import 'package:flyert/core/extensions/date_time_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:pull_to_refresh_notification/pull_to_refresh_notification.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui show Image;

class _FKHeaderRefreshConfig {
  static const double maxDragOffset = 100;
  static const double refreshOffset = 44;
  static const double reachToRefreshOffset = 54;
  static const Duration pullBackDuration = Duration(milliseconds: 250);
}

class FKHeaderRefreshController {
  bool allowRefresh = true;
  PullToRefreshIndicatorMode? mode;
  final GlobalKey<PullToRefreshNotificationState> refreshKey =
      GlobalKey<PullToRefreshNotificationState>();

  void showRefresh() {
    FKPrint.error('mode-$mode');
    if (mode == PullToRefreshIndicatorMode.done ||
        mode == PullToRefreshIndicatorMode.canceled ||
        mode == null) {
      if (refreshKey.currentState?.mounted ?? false) {
        refreshKey.currentState?.show(
            notificationDragOffset:
                _FKHeaderRefreshConfig.reachToRefreshOffset + 1);
      }
    }
  }

  void finishRefresh() {
    if (mode == PullToRefreshIndicatorMode.refresh ||
        mode == PullToRefreshIndicatorMode.error ||
        mode == PullToRefreshIndicatorMode.snap) {
      if (refreshKey.currentState?.mounted ?? false) {
        refreshKey.currentState?.dismiss(PullToRefreshIndicatorMode.done);
      }
    }
  }

  void dispose() {
    refreshKey.currentState?.dispose();
  }
}

class FKHeaderRefreshNotification extends StatelessWidget {
  const FKHeaderRefreshNotification({
    super.key,
    required this.onRefresh,
    this.notificationPredicate,
    this.controller,
    required this.child,
  });
  final Widget child;
  final Future<bool> Function() onRefresh;
  final bool Function(ScrollNotification notification)? notificationPredicate;
  final FKHeaderRefreshController? controller;
  //   this.color,
  //   this.pullBackOnRefresh = false,

  //   this.armedDragUpCancel = true,
  //   this.pullBackCurve = Curves.linear,
  //   this.reverse = false,
  //   this.pullBackOnError = false,
  //   this.pullBackDuration = const Duration(milliseconds: 400),
  //   this.refreshOffset,
  //   this.reachToRefreshOffset,

  @override
  Widget build(BuildContext context) {
    return PullToRefreshNotification(
      key: controller?.refreshKey,
      onRefresh: onRefresh,
      notificationPredicate:
          notificationPredicate ?? defaultNotificationPredicate,
      maxDragOffset: _FKHeaderRefreshConfig.maxDragOffset,
      pullBackDuration: _FKHeaderRefreshConfig.pullBackDuration,
      refreshOffset: _FKHeaderRefreshConfig.refreshOffset,
      reachToRefreshOffset: _FKHeaderRefreshConfig.reachToRefreshOffset,
      child: child,
    );
  }

  //return true so that we can handle inner scroll notification
  bool defaultNotificationPredicate(ScrollNotification notification) {
    return controller?.allowRefresh ?? true;
    //return notification.depth == 0;
  }
}

class FKHeaderRefreshContainer extends StatefulWidget {
  const FKHeaderRefreshContainer({super.key, this.color, this.controller});
  final Color? color;
  final FKHeaderRefreshController? controller;

  @override
  State<FKHeaderRefreshContainer> createState() =>
      _FKHeaderRefreshContainerState();
}

class _FKHeaderRefreshContainerState extends State<FKHeaderRefreshContainer> {
  late DateTime? _lastRefreshTime;
  @override
  void initState() {
    super.initState();
    _lastRefreshTime = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefreshContainer((info) {
      widget.controller?.mode = info?.mode;

      if (info != null) {
        final view = _buildContentView(info);
        if (info.mode == PullToRefreshIndicatorMode.done) {
          _lastRefreshTime = DateTime.now();
        }
        return view;
      }
      return Container();
    });
  }

  Widget _buildContentView(PullToRefreshScrollNotificationInfo info) {
    final double dragOffset = info.dragOffset ?? 0.0;

    final DateTime time = _lastRefreshTime ?? DateTime.now();
    double fillPercent =
        (dragOffset - 20) / (_FKHeaderRefreshConfig.maxDragOffset - 40);
    if (fillPercent < 0) {
      fillPercent = 0;
    }

    String text = '${info.mode}';
    if (info.mode == PullToRefreshIndicatorMode.armed) {
      text = '松开立即刷新';
    } else if (info.mode == PullToRefreshIndicatorMode.refresh ||
        info.mode == PullToRefreshIndicatorMode.snap ||
        info.mode == PullToRefreshIndicatorMode.error) {
      text = '正在刷新数据中...';
      fillPercent = 1;
    } else if (info.mode == PullToRefreshIndicatorMode.done) {
      text = '正在刷新数据中...';
      fillPercent = 0;
    } else if (info.mode == PullToRefreshIndicatorMode.drag) {
      text = '下拉可以刷新';
    } else if (info.mode == PullToRefreshIndicatorMode.canceled) {
      text = '取消刷新';
      fillPercent = 0;
    }
    if (dragOffset <= 2) {
      //优化经常被系统断点问题
      return Container();
    }
    final TextStyle ts = const TextStyle(
      color: FKColor.grayColor,
      fontWeight: FkFont.boldFontWeight,
    ).copyWith(fontSize: 14);
    return Container(
      height: dragOffset,
      color: widget.color ?? Colors.transparent,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0.0,
            right: 0.0,
            // top: top,
            bottom: 0.0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Container(
                    alignment: Alignment.centerRight,
                    margin: const EdgeInsets.only(right: 0.0),
                    child: RefreshImage(fillPercent),
                  ),
                ),
                Column(
                  children: <Widget>[
                    Text(text, style: ts),
                    const SizedBox(
                      height: 2,
                    ),
                    Text(
                      '最后更新: ${DateFormat('yyyy-MM-dd hh:mm').format(time)}',
                      style: ts.copyWith(fontSize: 12),
                    ),
                    const SizedBox(
                      height: 2,
                    ),
                  ],
                ),
                const Spacer(),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class RefreshImage extends StatelessWidget {
  const RefreshImage(
    this.fillPercent, {
    super.key,
  });

  final double fillPercent;

  @override
  Widget build(BuildContext context) {
    // 332 78
    return ExtendedImage.asset(
      FKConString.defaultPlaceHolder,
      width: 66,
      height: 13,
      afterPaintImage: (Canvas canvas, Rect rect, ui.Image image, Paint paint) {
        final double imageHeight = image.height.toDouble();
        final double imageWidth = image.width.toDouble();
        final Size size = rect.size;
        final double y = (1 - min(fillPercent, 1)) * imageHeight;

        canvas.drawImageRect(
          image,
          Rect.fromLTWH(0.0, y, imageWidth, imageHeight - y),
          Rect.fromLTWH(rect.left, rect.top + y / imageHeight * size.height,
              size.width, (imageHeight - y) / imageHeight * size.height),
          Paint()
            ..colorFilter =
                const ColorFilter.mode(FKColor.blueColor, BlendMode.srcIn)
            ..isAntiAlias = false
            ..filterQuality = FilterQuality.low,
        );

        //canvas.restore();
      },
    );
  }
}
