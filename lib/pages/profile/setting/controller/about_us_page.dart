import 'package:flutter/material.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/constants/fk_string.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/wrappers/app_info.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';

class FKAboutUsPage extends StatefulWidget {
  const FKAboutUsPage({super.key});

  @override
  State<FKAboutUsPage> createState() => _FKAboutUsPageState();
}

class _FKAboutUsPageState extends State<FKAboutUsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FKColor.whiteColor,
      appBar: const FKNavigationBar(
        title: Text('关于我们'),
      ),
      body: Column(
        children: [
          Expanded(child: _buildScrollView()),
          _buildBottomView(),
        ],
      ),
    );
  }

  Widget _buildScrollView() {
    return SingleChildScrollView(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      child: Container(
        padding: const EdgeInsets.only(
            left: FKSize.commonEdge, right: FKSize.commonEdge),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              height: 10,
            ),
            Image.asset(
              FKEXString.assetsImagePath('logo_icon.png', type: 'default'),
              width: 100,
              height: 66,
            ),
            Text(
              '${FKAppInfo.version}（${FKAppInfo.buildNumber}）',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FkFont.normalFontWeight,
                  color: FKColor.blackColor),
            ),
            const SizedBox(
              height: 20,
            ),
            const Text(
              'FLYERT飞客是一个中文常旅客社交资讯平台。在这里，来自全球的“飞客”们分享真实的酒店评测、探店体验与旅行攻略。我们致力于汇聚优质出行资讯与隐藏玩法，让您的每一次商务或休闲出游都更具价值与乐趣',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FkFont.normalFontWeight,
                  color: FKColor.grayColor),
            ),
            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomView() {
    Widget view = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                FKRouteUtils.push(context,
                    const FKCommonWebPage(url: FKConString.serviceLink));
              },
              child: const Padding(
                padding: EdgeInsets.only(
                  top: 10,
                  left: 2,
                  bottom: 1,
                  right: 2,
                ),
                child: Text(
                  '用户协议',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FkFont.normalFontWeight,
                    color: FKColor.blueColor,
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(
                top: 10,
                left: 2,
                bottom: 1,
                right: 2,
              ),
              child: Text(
                '丨',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FkFont.normalFontWeight,
                  color: FKColor.blackColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                FKRouteUtils.push(context,
                    const FKCommonWebPage(url: FKConString.privicyLink));
              },
              child: const Padding(
                padding: EdgeInsets.only(
                  top: 10,
                  left: 2,
                  bottom: 1,
                  right: 2,
                ),
                child: Text(
                  '隐私政策',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FkFont.normalFontWeight,
                    color: FKColor.blueColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () {
            FKRouteUtils.push(context,
                const FKCommonWebPage(url: 'https://beian.miit.gov.cn'));
          },
          child: const Padding(
            padding: EdgeInsets.only(top: 1, bottom: 1, left: 2, right: 2),
            child: Text(
              '粤ICP备2023112076号-5A',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FkFont.normalFontWeight,
                color: FKColor.blueColor,
              ),
            ),
          ),
        ),
        const Text(
          'Copyright©2009-2024 飞客版权所有',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FkFont.normalFontWeight,
            color: FKColor.grayColor,
          ),
        ),
      ],
    );
    return SafeArea(child: view);
  }
}
