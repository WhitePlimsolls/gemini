import 'dart:math';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_string.dart';

class FKCacheImageView extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final double? minHeight;
  final double? maxHeight;

  final BoxFit? fit;
  final bool? showAd;
  final BorderRadiusGeometry? borderRadius;

  final void Function()? onTap;
  final void Function(double imageWidth, double imageHeight, String imageUrl)?
      imageLoadCompleted;

  final bool? isAvatar;

  const FKCacheImageView({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.minHeight,
    this.maxHeight,
    this.borderRadius,
    this.showAd = false,
    this.onTap,
    this.imageLoadCompleted,
    this.fit = BoxFit.cover, //裁剪
    this.isAvatar,
  });

  @override
  Widget build(BuildContext context) {
    Widget view = _buildImage(context);

    //add ad indicator
    if (showAd == true) {
      view = Stack(
        children: [
          view,
          Positioned(
            left: -1,
            bottom: -2,
            child: Container(
              width: 21,
              height: 11,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(1),
                ),
              ),
              child: Text('广告',
                  style: TextStyle(
                    fontSize: 7.sp,
                    color: FKColor.whiteColor,
                    fontWeight: FkFont.normalFontWeight,
                  ),
                  textAlign: TextAlign.center),
            ),
          ),
        ],
      );
    }
    //add borderRadius
    if (isAvatar ?? false) {
      view = ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular((height ?? 0) / 2)),
        child: view,
      );
    } else if (borderRadius is BorderRadius) {
      view = ClipRRect(
        borderRadius: borderRadius!,
        child: view,
      );
    }
    if (onTap != null) {
      view = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: view,
      );
    }
    return view;
  }

  Widget _buildImage(BuildContext context) {
    Widget view = ExtendedImage.network(
      url,
      width: width,
      height: height,
      fit: fit,
      // 添加加载占位图
      loadStateChanged: (state) {
        switch (state.extendedImageLoadState) {
          case LoadState.loading:
            return _buildPlaceholder();
          case LoadState.failed:
            return _buildPlaceholder();
          case LoadState.completed:
            return _imageLoadCompleted(state);
        }
      },
      // 缓存配置
      cache: true,
      enableLoadState: true,
      clearMemoryCacheWhenDispose: true,
    );
    return view;
  }

  Widget _imageLoadCompleted(ExtendedImageState state) {
    final img = state.extendedImageInfo?.image;
    final imgW = (img?.width ?? 0).toDouble();
    final imgH = (img?.height ?? 0).toDouble();
    if (imageLoadCompleted != null) {
      imageLoadCompleted?.call(imgW, imgH, url);
    }

    final fitSize = _fitImageSize(imgW, imgH);

    // 返回加载完成的图片
    return ExtendedRawImage(
      image: img,
      width: fitSize.width,
      height: fitSize.height,
      fit: fit,
    );
  }

  ({double? width, double? height}) _fitImageSize(
      double imgWidth, double imgHeight) {
    double? fitWidth = width;
    double? fitHeight = height;

    //fitHeight
    if (fitHeight == null || fitHeight == 0) {
      if (fitWidth != null && fitWidth > 0) {
        if (imgWidth > 0 && imgHeight > 0) {
          double cH = fitWidth / imgWidth * imgHeight;
          if (minHeight != null && minHeight! > 0) {
            cH = max(cH, minHeight!);
          }
          if (maxHeight != null && maxHeight! > 0) {
            cH = min(cH, maxHeight!);
          }
          fitHeight = cH;
        }
      }
    }
    return (width: fitWidth, height: fitHeight);
  }

  Widget _buildPlaceholder() {
    final fitSize = _fitImageSize(0, 0);

    if (isAvatar ?? false) {
      return Container(
        width: fitSize.width,
        height: fitSize.height,
        color: FKColor.grayForeBgColor,
        child: Center(
            child: AspectRatio(
          aspectRatio: 1,
          child: Image.asset(
            FKConString.avatarPlaceHolder,
            fit: BoxFit.contain,
          ),
        )),
      );
    }

    return Container(
      width: fitSize.width,
      height: fitSize.height,
      color: FKColor.grayForeBgColor,
      child: Center(
          child: AspectRatio(
        aspectRatio: 4.0 / 3.0,
        child: Padding(
          padding: EdgeInsets.all(
            (width != null && height != null)
                ? (width! < height! ? width! : height!) * 0.125
                : 2,
          ),
          child: Image.asset(
            FKConString.defaultPlaceHolder,
            fit: BoxFit.contain,
          ),
        ),
      )),
    );
  }

  static Future<bool> clearDiskCachedImages() async {
    return await clearDiskCachedImages();
  }
}
