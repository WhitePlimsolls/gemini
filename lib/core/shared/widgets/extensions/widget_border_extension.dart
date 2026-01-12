import 'dart:ui';
import 'package:flutter/material.dart';

extension WidgetLayer on Widget {
  Widget redLayer() {
    return addBorder(color: Colors.red);
  }

  Widget greenLayer() {
    return addBorder(color: Colors.green);
  }

  Widget purpleLayer() {
    return addBorder(color: Colors.purple);
  }

  // 1. 基础边线
  Widget addBorder({
    Color color = Colors.black,
    double width = 1.0,
    BorderRadius? radius,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: color,
          width: width,
        ),
        borderRadius: radius,
      ),
      child: this,
    );
  }

  // 2. 单边边线
  Widget addBorderSide({
    BorderSide top = BorderSide.none,
    BorderSide right = BorderSide.none,
    BorderSide bottom = BorderSide.none,
    BorderSide left = BorderSide.none,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: top,
          right: right,
          bottom: bottom,
          left: left,
        ),
      ),
      child: this,
    );
  }

  // 3. 虚线边框
  Widget addDashedBorder({
    Color color = Colors.black,
    double width = 1.0,
    List<double> dashPattern = const [5, 5],
    BorderRadius? radius,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: Colors.transparent,
        ),
      ),
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: color,
          strokeWidth: width,
          dashPattern: dashPattern,
          radius: radius,
        ),
        child: this,
      ),
    );
  }

  // 4. 渐变边框
  Widget addGradientBorder({
    required List<Color> colors,
    double width = 2.0,
    BorderRadius? radius,
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: begin,
          end: end,
        ),
        borderRadius: radius,
      ),
      child: Container(
        margin: EdgeInsets.all(width),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius?.subtract(BorderRadius.circular(width)),
        ),
        child: this,
      ),
    );
  }

  // 5. 阴影边框
  Widget addShadowBorder({
    Color color = Colors.black12,
    double blurRadius = 10.0,
    Offset offset = const Offset(0, 2),
    BorderRadius? radius,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: blurRadius,
            offset: offset,
          ),
        ],
      ),
      child: this,
    );
  }

  // 6. 带内边距的边框
  Widget addPaddedBorder({
    EdgeInsetsGeometry padding = const EdgeInsets.all(8.0),
    Color color = Colors.black,
    double width = 1.0,
    BorderRadius? radius,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: color,
          width: width,
        ),
        borderRadius: radius,
      ),
      child: Padding(
        padding: padding,
        child: this,
      ),
    );
  }

  // 7. 条件边框
  Widget addConditionalBorder({
    required bool condition,
    Color color = Colors.black,
    double width = 1.0,
    BorderRadius? radius,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: condition
            ? Border.all(
                color: color,
                width: width,
              )
            : null,
        borderRadius: radius,
      ),
      child: this,
    );
  }
}

// 虚线边框绘制器
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final List<double> dashPattern;
  final BorderRadius? radius;

  DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashPattern,
    this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final Path path = Path();
    if (radius != null) {
      path.addRRect(RRect.fromRectAndCorners(
        Rect.fromLTWH(0, 0, size.width, size.height),
        topLeft: radius?.topLeft ?? Radius.zero,
        topRight: radius?.topRight ?? Radius.zero,
        bottomLeft: radius?.bottomLeft ?? Radius.zero,
        bottomRight: radius?.bottomRight ?? Radius.zero,
      ));
    } else {
      path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    }

    final PathMetrics metrics = path.computeMetrics();
    for (final PathMetric metric in metrics) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double length = dashPattern[draw ? 0 : 1];
        if (draw) {
          canvas.drawPath(
            metric.extractPath(distance, distance + length),
            paint,
          );
        }
        distance += length;
        draw = !draw;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashPattern != dashPattern ||
        oldDelegate.radius != radius;
  }
}
