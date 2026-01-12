import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/shared/model/ad_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/wrappers/cache_image_wrapper.dart';
import 'package:flyert/core/wrappers/carousel_slider.dart';
import 'package:flyert/core/wrappers/dots_indicator.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/creditcard/main/view_model/creditcart_read_vm.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';

class FKCreditcardReadBannerView extends StatefulWidget {
  const FKCreditcardReadBannerView({super.key});

  @override
  State<FKCreditcardReadBannerView> createState() =>
      _FKCreditcardReadBannerViewState();
}

class _FKCreditcardReadBannerViewState
    extends State<FKCreditcardReadBannerView> {
  late FKDotsIndicatorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FKDotsIndicatorController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<FKCreditcardReadVM, FKNetWorkingStatus>(
        builder: (ctx, status, _) {
      return _buildContent(ctx);
    }, selector: (ctx, vm) {
      return vm.bannerStatus;
    });
  }

  Widget _buildContent(BuildContext context) {
    final list = context.read<FKCreditcardReadVM>().bannerList;
    final listCount = list?.length ?? 0;
    if (listCount == 0) {
      return Container();
    }

    final bannerWidth = ScreenUtil().screenWidth - FKSize.commonEdge * 2;
    final bannerHeight = bannerWidth / FKSize.adBannerScale;

    // top 18  343./75
    Widget view = FKLoopBanner(
      itemBuilder: (ctx, index, realIndex) {
        var model = list?.elementAtOrNull(index);
        return FKCacheImageView(
          height: bannerHeight,
          width: bannerWidth,
          showAd: model?.isAd,
          url: model?.commonImageUrl() ?? '',
          onTap: () {
            _adBannerAction(model, index);
          },
        );
      },
      height: bannerHeight,
      itemCount: list?.length,
      autoPlay: true,
      onPageChanged: (index) {
        _itemPageChanged(index);
      },
    );
    if (listCount > 1) {
      _controller.count = listCount;
      view = Stack(
        children: [
          view,
          Positioned(
              right: 0,
              bottom: 0,
              child: FKDotsIndicatorView(
                controller: _controller,
              )),
        ],
      );
    }
    view = ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: view,
    );
    view = Padding(
      padding: const EdgeInsets.only(
          top: 18, left: FKSize.commonEdge, right: FKSize.commonEdge),
      child: view,
    );
    return view;
  }

  void _adBannerAction(FKAdModel? model, int index) {
    final url = model?.clicklink;
    if (url != null && url.isNotEmpty) {
      FKRouteUtils.push(context, FKCommonWebPage(url: url));
    }
  }

  void _itemPageChanged(int index) {
    _controller.position = index.toDouble();
  }
}
