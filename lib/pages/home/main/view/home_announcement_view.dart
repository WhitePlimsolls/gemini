import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/shared/model/ad_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/wrappers/cache_image_wrapper.dart';
import 'package:flyert/core/wrappers/carousel_slider.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/home/main/view_model/home_page_vm.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';

class FKHomeAnnouncementView extends StatelessWidget {
  const FKHomeAnnouncementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<FKHomeVM, List<FKAdModel>?>(builder: (ctx, list, __) {
      if (list == null || list.isEmpty) {
        return const SizedBox.shrink();
      }
      final width = ScreenUtil().screenWidth - FKSize.commonEdge * 2;
      return SizedBox(
        height: 58,
        child: Column(
          children: [
            Center(
              child: Container(
                decoration: BoxDecoration(
                    color: FKColor.whiteColor,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1C244E)
                            .withOpacity(0.1), // 阴影颜色及透明度
                        offset: const Offset(0, 6), // 阴影偏移
                        blurRadius: 12, // 模糊半径
                        spreadRadius: 6, // 扩散半径
                      ),
                    ]),
                height: 42,
                width: width,
                child: _banner(ctx, list, width),
              ),
            )
          ],
        ),
      );
    }, selector: (_, vm) {
      return vm.announcementList;
    });
  }

  Widget _banner(BuildContext context, List<FKAdModel> list, double width) {
    return GestureDetector(
      child: FKLoopBanner(
        itemBuilder: (ctx, index, realIndex) {
          final model = list.elementAtOrNull(index);
          Widget imageView = Image.asset(
            'assets/images/home/home_dujia.png',
            width: 38,
            height: 17,
          );
          if (model?.homeicon.fkIsEmpty() == false) {
            imageView = FKCacheImageView(
              url: model?.homeicon ?? '',
              width: 38,
              height: 17,
            );
          }

          return SizedBox(
            width: width,
            child: Row(
              children: [
                const SizedBox(
                  width: 10,
                ),
                imageView,
                const SizedBox(
                  width: 7,
                ),
                Expanded(
                    child: Text(
                  _titleForAdModel(model),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 14,
                      color: FKColor.blackColor,
                      fontWeight: FontWeight.normal),
                )),
                const SizedBox(
                  width: 7,
                ),
              ],
            ),
          );
        },
        scrollDirection: Axis.vertical,
        autoPlay: true,
        itemCount: list.length,
      ),
      onTap: () {
        final model = list.elementAtOrNull(0);
        final url = model?.clicklink;
        if (url != null && url.isNotEmpty) {
          FKRouteUtils.push(context, FKCommonWebPage(url: url));
        }
      },
    );
  }

  String _titleForAdModel(FKAdModel? model) {
    if (model == null) {
      return '';
    }
    if (!model.paraTitle.fkIsEmpty()) {
      return model.paraTitle ?? '';
    }
    return model.title ?? '';
  }
}
