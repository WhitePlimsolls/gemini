import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/shared/model/api_settings_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/wrappers/cache_image_wrapper.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/home/main/view_model/home_page_vm.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';

class FKHomeDiamondView extends StatelessWidget {
  const FKHomeDiamondView({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<FKHomeVM, List<FKHomeDiamondModel>?>(
        builder: (ctx, list, _) {
          if (list.fkIsEmpty()) {
            return const SizedBox.shrink();
          }

          const edge = FKSize.commonEdge;
          const height = 78.0 + 16.0;
          final count = list?.length ?? 0;
          final itemWidth =
              (ScreenUtil().screenWidth - edge * 2.0) / min(5, count);

          return SizedBox(
            height: height,
            child: GridView.builder(
              padding: const EdgeInsets.only(left: edge, right: edge),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1,
                  mainAxisSpacing: 0,
                  crossAxisSpacing: 0,
                  childAspectRatio: height / itemWidth),
              scrollDirection: Axis.horizontal,
              // 数据源的长度
              itemCount: count,
              // 构建每个网格项的方法
              itemBuilder: (BuildContext ctx, int index) {
                final model = list?.elementAtOrNull(index);
                return _itemForModel(ctx, model);
              },
            ),
          );
        },
        selector: (_, vm) => vm.diamondList);
  }

  Widget _itemForModel(BuildContext ctx, FKHomeDiamondModel? model) {
    if (model == null) {
      return const SizedBox.shrink();
    }
    Widget imageView = FKCacheImageView(
      url: model.imageurl ?? '',
      width: 32,
      height: 32,
      fit: BoxFit.contain,
    );

    if (model.hot == true) {
      Widget hotIcon = Image.asset('assets/images/home/home_hot.png',
          width: 24, height: 14, fit: BoxFit.cover);
      if (model.hoticon != null) {
        hotIcon = Container(
          constraints: const BoxConstraints(maxHeight: 16),
          child: IntrinsicWidth(
            child: FKCacheImageView(
              url: model.hoticon ?? '',
              fit: BoxFit.fitHeight,
            ),
          ),
        );
      }

      imageView = Stack(
        clipBehavior: Clip.none,
        children: [
          imageView,
          Positioned(
            left: 32 - 6,
            top: -4,
            child: hotIcon,
          ),
        ],
      );
      // home_hot.png
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          const SizedBox(
            height: 12,
          ),
          imageView,
          const SizedBox(
            height: 8,
          ),
          Text(
            model.title ?? '',
            maxLines: 1,
            overflow: TextOverflow.visible,
            style: TextStyle(
                color: FKColor.blackColor,
                fontSize: 13.sp,
                fontWeight: FkFont.normalFontWeight),
          )
        ],
      ),
      onTap: () {
        final url = model.url;
        if (url != null && url.isNotEmpty) {
          FKRouteUtils.push(ctx, FKCommonWebPage(url: url));
        }
      },
    );
  }
}
