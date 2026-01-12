import 'package:flutter/cupertino.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/wrappers/cache_image_wrapper.dart';

Widget fkHomeWaterfallCell(
    {required FKThreadModel item, required double itemWidth}) {
  final imageView = _buildThreadImage(item, itemWidth);
  Widget view = Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      imageView,
      Padding(
        padding: const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 8),
        child: Text(
          item.subject ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FkFont.boldFontWeight,
              fontFamily: FkFont.pingFangTCRegular),
        ),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(
            width: 10,
          ),
          FKCacheImageView(
            url: item.avatar ?? '',
            isAvatar: true,
            width: 16,
            height: 16,
          ),
          const SizedBox(
            width: 5,
          ),
          Expanded(
            child: Text(
              item.author ?? '',
              style: const TextStyle(
                fontFamily: FkFont.pingFangTCRegular,
                fontSize: 12,
                fontWeight: FkFont.normalFontWeight,
                color: FKColor.grayColor,
              ),
              overflow: TextOverflow.ellipsis, // 文本溢出显示省略号
              maxLines: 1, // 限制为单行
            ),
          ),
          Image.asset(
            FKEXString.assetsImagePath(
                (item.isflower ?? false)
                    ? 'flower_selected.png'
                    : 'flower_icon.png',
                type: 'home'),
            width: 12,
            height: 12,
          ),
          const SizedBox(
            width: 2,
          ),
          Text(
            '${item.flowers ?? 0}',
            style: const TextStyle(
              fontFamily: FkFont.pingFangTCRegular,
              fontSize: 10,
              fontWeight: FkFont.normalFontWeight,
              color: FKColor.grayColor,
            ),
          ),
          const SizedBox(
            width: 10,
          ),
        ],
      ),
      const SizedBox(
        height: 15,
      ),
    ],
  );

  return Container(
    clipBehavior: Clip.antiAlias,
    decoration: const BoxDecoration(
      color: FKColor.whiteColor,
      borderRadius: BorderRadius.all(
        Radius.circular(4),
      ),
      boxShadow: [
        BoxShadow(
          color: Color(0xFFE2E2E2),
          spreadRadius: 3,
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: view,
  );
}

Widget _buildThreadImage(FKThreadModel item, double itemWidth) {
  final url = _imageUrlWithItem(item);

  double imgW = item.netImgWidth ?? 0;
  double imgH = item.netImgHeight ?? 0;
  void Function(double width, double height, String url)? imgHandle;
  double? fitH;
  if (imgW == 0 || imgH == 0) {
    imgHandle = (double imageWidth, double imageHeight, String imageUrl) {
      if (url != imageUrl) {
        return;
      }
      if (imageWidth > 0 && imageHeight > 0) {
        item.netImgWidth = imageWidth;
        item.netImgHeight = imageHeight;
      }
    };
  } else {
    fitH = _calculateImageHeight(itemWidth, imgW, imgH);
  }
  Widget view = FKCacheImageView(
    width: itemWidth,
    minHeight: itemWidth / 4.0 * 3.0,
    maxHeight: itemWidth / 3.0 * 4.0,
    height: fitH,
    url: url,
    imageLoadCompleted: imgHandle,
  );
  return view;
}

double _calculateImageHeight(double itemW, double imgW, double imgH) {
  final minH = itemW * 3.0 / 4.0;
  final maxH = itemW * 4.0 / 3.0;
  double height;
  if (imgW > 0 && imgH > 0) {
    height = itemW * imgH / imgW;
    if (height < minH) {
      height = minH;
    }
    if (height > maxH) {
      height > maxH;
    }
  } else {
    height = (minH + maxH) / 2;
  }
  return height;
}

String _imageUrlWithItem(FKThreadModel item) {
  var url = '';
  if (!item.pushedaidPic.fkIsEmpty()) {
    url = item.pushedaidPic ?? '';
  } else if (!item.attachmentsNew.fkIsEmpty()) {
    final model = item.attachmentsNew?.first;
    url = model?.imageurl ?? '';
  } else if (!item.attachments.fkIsEmpty()) {
    final model = item.attachments?.first;
    url = model?.imageurl ?? '';
  }
  return url;
}
