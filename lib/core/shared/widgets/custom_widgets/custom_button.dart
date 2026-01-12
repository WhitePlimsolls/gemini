import 'package:flutter/material.dart';

enum ImageTextDirection {
  horizontal, // 图文水平排列
  vertical, // 图文垂直排列
}

class FKCustomButton extends StatelessWidget {
  final String? text; // 文字内容（可选）
  final TextStyle? textStyle; // 文字样式
  final String? imagePath; // 图片路径（可选）
  final double? imageWidth; // 图片宽度
  final double? imageHeight; // 图片高度
  final Color? imageColor; // 图片颜色
  final ImageTextDirection direction; // 图文排列方向
  final double spacing; // 图文间距
  final VoidCallback? onPressed; // 点击回调
  final Color? backgroundColor; // 按钮背景色
  final EdgeInsetsGeometry? padding; // 内边距
  final BorderRadius? borderRadius; // 圆角
  final BoxBorder? border; // 边框
  final bool enabled; // 是否启用
  final double? width; // 按钮宽度
  final double? height; // 按钮高度
  final Widget? imageWidget; // 自定义图片Widget

  const FKCustomButton({
    Key? key,
    this.text,
    this.textStyle,
    this.imagePath,
    this.imageWidth = 24.0,
    this.imageHeight = 24.0,
    this.imageColor,
    this.direction = ImageTextDirection.horizontal,
    this.spacing = 8.0,
    this.onPressed,
    this.backgroundColor,
    this.padding,
    this.borderRadius,
    this.border,
    this.enabled = true,
    this.width,
    this.height,
    this.imageWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 构建图片Widget
    Widget? imageContent;
    if (imageWidget != null) {
      imageContent = imageWidget;
    } else if (imagePath != null) {
      imageContent = Image.asset(
        imagePath!,
        width: imageWidth,
        height: imageHeight,
        fit: BoxFit.contain,
        color: imageColor,
      );
    }

    // 构建文字Widget
    Widget? textContent;
    if (text != null) {
      textContent = Text(
        text!,
        style: textStyle ?? Theme.of(context).textTheme.bodyMedium,
      );
    }

    // 根据方向构建主内容
    Widget? mainContent;
    if (imageContent != null && textContent != null) {
      // 同时有图片和文字
      List<Widget> children = direction == ImageTextDirection.horizontal
          ? [imageContent, SizedBox(width: spacing), textContent]
          : [imageContent, SizedBox(height: spacing), textContent];

      mainContent = direction == ImageTextDirection.horizontal
          ? Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: children,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: children,
            );
    } else {
      // 只有图片或只有文字
      mainContent = imageContent ?? textContent ?? const SizedBox();
    }

    // 构建按钮
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: borderRadius,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.5,
          child: Container(
            alignment: Alignment.center,
            width: width,
            height: height,
            padding: padding ?? const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: borderRadius,
              border: border,
            ),
            child: Center(child: mainContent),
          ),
        ),
      ),
    );
  }
}
