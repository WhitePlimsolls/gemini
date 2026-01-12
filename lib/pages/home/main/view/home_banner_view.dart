import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/shared/model/ad_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/vendor/platform.dart';
import 'package:flyert/core/wrappers/cache_image_wrapper.dart';
import 'package:flyert/core/wrappers/carousel_slider.dart';
import 'package:flyert/core/wrappers/dots_indicator.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/home/main/view_model/home_page_vm.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';

class FKHomeBannerView extends StatefulWidget {
  final void Function()? onTap;
  const FKHomeBannerView({super.key, this.onTap});

  @override
  State<FKHomeBannerView> createState() => _FKHomeBannerViewState();
}

class _FKHomeBannerViewState extends State<FKHomeBannerView> {
  late final FKDotsIndicatorController _controller;
  @override
  void initState() {
    super.initState();
    _controller = FKDotsIndicatorController();
  }

  @override
  void dispose() {
    lhytest();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<FKHomeVM, List<FKAdModel>?>(
      selector: (_, vm) => vm.bannerList,
      builder: (ctx, list, __) {
        if (list.fkIsEmpty()) {
          return const SizedBox.shrink();
        }
        final width = ScreenUtil().screenWidth;
        final height = width / 750.0 * 636.0;
        _controller.count = list?.length ?? 0;

        return Stack(
          children: [
            FKLoopBanner(
              itemBuilder: (ctx, index, realIndex) {
                var model = list?.elementAtOrNull(index);
                return FKCacheImageView(
                  height: height,
                  width: width,
                  showAd: model?.isAd,
                  url: model?.commonImageUrl() ?? '',
                  onTap: () {
                    _itemAction(model, index);
                  },
                );
              },
              height: height,
              itemCount: list?.length,
              autoPlay: true,
              onPageChanged: (index) {
                _itemPageChanged(index);
              },
            ),
            Positioned(
                left: 0,
                bottom: 0,
                child: RepaintBoundary(
                    child: CustomPaint(
                  painter: FKHomeBannerPainter(
                    color: FKColor.whiteColor,
                  ),
                  child: SizedBox(
                    width: width,
                    height: 10,
                  ),
                ))),
            Positioned(
                left: 0,
                right: 0,
                bottom: 15,
                child: Center(
                  child: FKDotsIndicatorView(
                    controller: _controller,
                  ),
                )),
          ],
        );
      },
    );
  }

  void _itemPageChanged(int index) {
    _controller.position = index.toDouble();
  }

  void _itemAction(FKAdModel? model, int index) {
    final clickLink = model?.clicklink;
    if (clickLink != null) {
      FKRouteUtils.push(context, FKCommonWebPage(url: clickLink));
    }
    widget.onTap?.call();
  }
}

class FKHomeBannerPainter extends CustomPainter {
  final Color color;

  FKHomeBannerPainter({
    this.color = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true // 添加抗锯齿
      ..strokeWidth = 0.1; // 设置线宽

    final radius =
        (size.width * size.width / 2.0 / 2.0 + size.height * size.height) /
            size.height /
            2.0;
    final path = Path()
      ..moveTo(0, size.height)
      ..arcToPoint(
        Offset(size.width, size.height),
        radius: Radius.circular(radius),
      )
      ..close();

    canvas.drawPath(path, paint);
    // canvas.drawCircle(Offset(size.width / 2, radius), radius, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
