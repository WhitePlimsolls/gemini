import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/constants/fk_string.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/wrappers/app_info.dart';
import 'package:flyert/core/wrappers/preferences.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_page.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';

class FKLaunchPrivicyPage extends StatefulWidget {
  const FKLaunchPrivicyPage({super.key});

  @override
  State<FKLaunchPrivicyPage> createState() => _FKLaunchPrivicyPageState();
}

class _FKLaunchPrivicyPageState extends State<FKLaunchPrivicyPage> {
  late final TapGestureRecognizer _privacyTap;
  late final TapGestureRecognizer _serviceTap;

  @override
  void initState() {
    super.initState();
    _privacyTap = TapGestureRecognizer();
    _privacyTap.onTap = _onTapPrivicy;
    _serviceTap = TapGestureRecognizer();
    _serviceTap.onTap = _onTapService;
  }

  @override
  void dispose() {
    _privacyTap.dispose();
    _serviceTap.dispose();
    super.dispose();
  }

  void _onTapService() {
    FKRouteUtils.push(
        context, const FKCommonWebPage(url: FKConString.serviceLink));
  }

  void _onTapPrivicy() {
    FKRouteUtils.push(
        context, const FKCommonWebPage(url: FKConString.privicyLink));
  }

  void _exit() {
    exit(0);
  }

  void _continue() async {
    await FKPreference.setStringForKey(
        FKPreference.firstPrivicyLoad, FKAppInfo.version);
    if (mounted) {
      FKRouteUtils.pushAndRemoveUntil(context, const FKTabBarPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget bg = ColoredBox(
      color: FKColor.whiteColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            FKEXString.assetsImagePath('logo_icon.png', type: 'default'),
            width: 50.0 / 197 * 300,
            height: 50,
          ),
          const SizedBox(
            height: 30,
          ),
        ],
      ),
    );
    final contentW = FKSize.commonContentWidth();
    Widget view = ColoredBox(
      color: FKColor.blackColor.withOpacity(0.3),
      child: Center(
        child: Container(
          decoration: BoxDecoration(
            color: FKColor.whiteColor,
            borderRadius: BorderRadius.circular(8),
          ),
          width: contentW,
          padding:
              const EdgeInsets.only(top: 25, bottom: 20, left: 12, right: 12),
          child: _buildContentView(contentW - 12 * 2),
        ),
      ),
    );
    return Scaffold(
      body: SizedBox(
        child: Stack(
          children: [
            Positioned.fill(child: bg),
            Positioned(top: 0, left: 0, bottom: 0, right: 0, child: view)
          ],
        ),
      ),
    );
  }

  Widget _buildContentView(double width) {
    Widget view = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '个人隐私保护指引',
              style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FkFont.boldFontWeight,
                  color: FKColor.blackColor),
            ),
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 300,
          child: _buildText(),
        ),
        const SizedBox(
          height: 15,
        ),
        Text(
          '如您同意，请点击下方按钮开始接受我们的服务。',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.start,
          style: TextStyle(
            fontSize: 14,
            color: FKColor.blackColor.withOpacity(0.8),
            fontWeight: FkFont.normalFontWeight,
          ),
        ),
        const SizedBox(
          height: 15,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            GestureDetector(
              onTap: _exit,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: FKColor.blueColor, width: 1),
                ),
                width: width * 3 / 8,
                height: 40,
                child: const Center(
                  child: Text(
                    '不同意',
                    style: TextStyle(
                      fontSize: 15,
                      color: FKColor.blueColor,
                      fontWeight: FkFont.normalFontWeight,
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: _continue,
              child: Container(
                decoration: BoxDecoration(
                  color: FKColor.blueColor,
                  borderRadius: BorderRadius.circular(22.5),
                ),
                width: width * 3 / 8,
                height: 40,
                child: const Center(
                  child: Text(
                    '同意并继续',
                    style: TextStyle(
                      fontSize: 15,
                      color: FKColor.whiteColor,
                      fontWeight: FkFont.normalFontWeight,
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ],
    );
    return view;
  }

  Widget _buildText() {
    const double paraH = 25;
    return SingleChildScrollView(
      child: Text.rich(
        TextSpan(children: [
          const TextSpan(text: '感谢您信任并使用飞客。\n'),
          const WidgetSpan(
              child: SizedBox(
            height: paraH,
          )),
          const TextSpan(text: '我们将通过'),
          TextSpan(
            text: '《服务协议》',
            style: const TextStyle(
              color: FKColor.blueColor,
              decoration: TextDecoration.underline,
              decorationColor: FKColor.blueColor,
            ),
            recognizer: _serviceTap,
          ),
          const TextSpan(text: '和'),
          TextSpan(
            text: '《隐私政策》',
            style: const TextStyle(
              color: FKColor.blueColor,
              decoration: TextDecoration.underline,
              decorationColor: FKColor.blueColor,
            ),
            recognizer: _privacyTap,
          ),
          const TextSpan(text: '帮助您了解我们收集、使用、存储和共享个人信息情况以及您享有的相关权利。特向您说明如下：\n'),
          const WidgetSpan(
              child: SizedBox(
            height: paraH,
          )),
          const TextSpan(
            text: '1、在您使用飞客浏览服务时，我们将收集您的设备信息、操作日志及浏览记录等信息。\n',
          ),
          const WidgetSpan(
              child: SizedBox(
            height: paraH,
          )),
          const TextSpan(
            text: '2、在您使用飞客发布内容、分享、评论、收藏等服务时，我们需要获取您设备的相册权限、位置权限等信息。\n',
          ),
          const WidgetSpan(
              child: SizedBox(
            height: paraH,
          )),
          const TextSpan(
            text: '3、您可以在相关页面访问、修改、删除您的个人信息或管理您的授权。\n',
          ),
          const WidgetSpan(
              child: SizedBox(
            height: paraH,
          )),
          const TextSpan(
            text: '4、我们会采用行业内先进的安全技术来保护您的个人信息。未经您同意，我们不会从第三方处获取、共享或向其提供您的信息。\n',
          ),
          const WidgetSpan(
              child: SizedBox(
            height: paraH,
          )),
          const TextSpan(text: '您可以通过阅读完整版'),
          TextSpan(
            text: '《服务协议》',
            style: const TextStyle(
              color: FKColor.blueColor,
              decoration: TextDecoration.underline,
              decorationColor: FKColor.blueColor,
            ),
            recognizer: _serviceTap,
          ),
          const TextSpan(text: '和'),
          TextSpan(
            text: '《隐私政策》',
            style: const TextStyle(
              color: FKColor.blueColor,
              decoration: TextDecoration.underline,
              decorationColor: FKColor.blueColor,
            ),
            recognizer: _privacyTap,
          ),
          const TextSpan(text: '了解详细信息。'),
        ]),
        style: TextStyle(
            fontSize: 13,
            color: FKColor.blackColor.withOpacity(0.8),
            fontWeight: FkFont.normalFontWeight,
            height: 1.5),
      ),
    );
  }
}
