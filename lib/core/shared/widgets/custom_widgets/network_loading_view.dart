import 'package:flutter/cupertino.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/wrappers/gif_wrapper.dart';

class FKNetworkingLoadingView extends StatelessWidget {
  const FKNetworkingLoadingView(
    this.status, {
    super.key,
    this.onErrorPressed,
    this.emptyString = '抱歉，暂无数据',
    this.errorString = '加载失败，点击重试',
    this.topPercent = 0.3,
    this.webLoading = true,
  });
  final FKNetWorkingStatus status;
  final VoidCallback? onErrorPressed;
  final String emptyString;
  final String errorString;
  final double topPercent;
  final bool webLoading;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case FKNetWorkingStatus.successEmpty:
        return _emptyView(context);
      case FKNetWorkingStatus.failed:
        return _errorView(context);
      default:
        return _loadingView(context);
    }
  }

  Widget _loadingView(BuildContext ctx) {
    Widget view;
    double height;

    if (webLoading) {
      height = 50;
      view = FKGifView(
        path: FKEXString.assetsImagePath('gif_logo.gif', type: 'default'),
        height: height,
      );
    } else {
      height = 30;
      view = const CupertinoActivityIndicator(
        radius: 15,
      );
    }

    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned(
              top: (MediaQuery.of(ctx).size.height - height) * topPercent,
              left: FKSize.commonEdge,
              right: FKSize.commonEdge,
              child: view)
        ],
      ),
    );
  }

  Widget _emptyView(BuildContext ctx) {
    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned(
              top: (MediaQuery.of(ctx).size.height - 126 - 30) * topPercent,
              left: FKSize.commonEdge,
              right: FKSize.commonEdge,
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/empty/common_empty.png',
                    width: 126,
                    height: 126,
                    alignment: Alignment.center, // 左右居中
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Text(
                    emptyString,
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(color: FKColor.grayColor, fontSize: 14),
                  )
                ],
              ))
        ],
      ),
    );
  }

  Widget _errorView(BuildContext ctx) {
    return GestureDetector(
        onTap: onErrorPressed,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.expand(
          child: Stack(
            children: [
              Positioned(
                  top: (MediaQuery.of(ctx).size.height - 126 - 30) * topPercent,
                  left: FKSize.commonEdge,
                  right: FKSize.commonEdge,
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/empty/common_failed.png',
                        width: 126,
                        height: 126,
                        alignment: Alignment.center, // 左右居中
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        errorString,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xFF666666), fontSize: 13),
                      )
                    ],
                  ))
            ],
          ),
        ));
  }
}
