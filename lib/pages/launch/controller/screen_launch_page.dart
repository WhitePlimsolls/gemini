import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/extensions/string_extension.dart';

class FKScreenLaunchPage extends StatefulWidget {
  final double second;
  final Widget Function()? nextHandle;
  const FKScreenLaunchPage({
    super.key,
    this.second = 0.5,
    this.nextHandle,
  });

  @override
  State<FKScreenLaunchPage> createState() => _FKScreenLaunchPageState();
}

class _FKScreenLaunchPageState extends State<FKScreenLaunchPage> {
  @override
  void initState() {
    super.initState();
    final sec = (widget.second * 1000).toInt();
    Future.delayed(Duration(milliseconds: sec), () {
      if (!mounted) {
        return;
      }
      final handel = widget.nextHandle;
      if (handel == null) {
        return;
      }
      final page = handel.call();
      FKRouteUtils.pushAndRemoveUntil(context, page);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget view = Scaffold(
      body: Container(
        color: FKColor.whiteColor,
        child: SafeArea(
          child: SizedBox.expand(
            child: _buildContentView(),
          ),
        ),
      ),
    );
    // return AnnotatedRegion(
    //   value: SystemUiOverlayStyle.dark,
    //   child: view,
    // );
    return view;
  }

  Widget _buildContentView() {
    final width = ScreenUtil().screenWidth * 0.4;
    final height = width / 300 * 197;
    final oriY = ScreenUtil().screenHeight * 0.3 - height / 2;
    final bottomW = min(234, ScreenUtil().screenWidth * 0.8).toDouble();
    Widget view = Column(
      children: [
        SizedBox(
          height: oriY,
        ),
        Image.asset(
          FKEXString.assetsImagePath('logo_icon', type: 'default'),
          width: width,
        ),
        const Spacer(),
        Image.asset(
          FKEXString.assetsImagePath('launch_bottom', type: 'default'),
          width: bottomW,
        ),
        const SizedBox(
          height: 20,
        ),
      ],
    );
    return view;
  }
}
