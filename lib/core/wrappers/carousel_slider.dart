import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class FKLoopBanner extends StatelessWidget {
  final int? itemCount;
  final double? height;
  final Widget Function(BuildContext context, int index, int realIndex)
      itemBuilder;

  final void Function(int)? onPageChanged;

  final Axis scrollDirection;
  final bool autoPlay;
  final ScrollPhysics? scrollPhysics;

  final Duration autoPlayInterval;
  final Duration autoPlayAnimationDuration;
  final double viewportFraction;

  const FKLoopBanner({
    super.key,
    required this.itemBuilder,
    this.itemCount,
    this.height,
    this.viewportFraction = 1.0,
    this.scrollDirection = Axis.horizontal,
    this.autoPlay = false,
    this.scrollPhysics,
    this.autoPlayInterval = const Duration(seconds: 5),
    this.autoPlayAnimationDuration = const Duration(milliseconds: 300),
    this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (itemCount == null || itemCount! <= 0) {
      return const SizedBox.shrink();
    }
    if (itemCount == 1) {
      if (scrollDirection == Axis.horizontal) {
        return Column(
          children: [
            Center(
              child: itemBuilder(context, 0, 0),
            )
          ],
        );
      }
      return Row(
        children: [
          Center(
            child: itemBuilder(context, 0, 0),
          )
        ],
      );
    }
    return CarouselSlider.builder(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      options: CarouselOptions(
        height: height,
        viewportFraction: viewportFraction,
        scrollDirection: scrollDirection,
        autoPlay: autoPlay,
        autoPlayInterval: autoPlayInterval,
        autoPlayAnimationDuration: autoPlayAnimationDuration,
        scrollPhysics: scrollPhysics,
        onPageChanged: (index, reason) {
          onPageChanged?.call(index);
        },
      ),
    );
  }
}
