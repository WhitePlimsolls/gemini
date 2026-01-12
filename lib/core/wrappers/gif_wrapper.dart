import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:gif/gif.dart';

class FKGifView extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final Duration duration;
  final bool once;

  const FKGifView({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.duration = const Duration(seconds: 2),
    this.once = false,
  });

  @override
  Widget build(BuildContext context) {
    // NetworkImage
    return Gif(
      image: AssetImage(path),
      width: width,
      height: height,
      duration: duration,
      autostart: once ? Autostart.once : Autostart.loop,
    );
  }
}
