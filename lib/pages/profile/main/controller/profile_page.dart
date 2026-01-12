import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_page_key.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_page_state.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/app_info.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/profile/main/view/profile_header_view.dart';
import 'package:flyert/pages/profile/main/view_model/profile_title_vm.dart';
import 'package:flyert/pages/profile/setting/controller/setting_page.dart';
import 'package:flyert/pages/test_demo/test_page.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FKProfilePage extends StatefulWidget {
  const FKProfilePage({super.key});

  @override
  State<FKProfilePage> createState() {
    return FKProfilePageState();
  }
}

class FKProfilePageState extends FKBasePageState<FKProfilePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _scrollController = ScrollController();
  final _titleVM = FKProfileTitleVM();
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollViewDidScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollViewDidScroll);
    _scrollController.dispose();
    _titleVM.dispose();

    super.dispose();
  }

  void refershCurrentPage() {}

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return VisibilityDetector(
        key: const Key(FKPageKey.profilePage),
        child: _pageContent(context),
        onVisibilityChanged: (VisibilityInfo info) {
          _onPageVisibaledChange(info);
        });
  }

  Widget _pageContent(BuildContext ctx) {
    return ChangeNotifierProvider(
      create: (context) => _titleVM,
      child: Scaffold(
        appBar: _appBar(),
        backgroundColor: Colors.white,
        body: _buildBodyView(),
      ),
    );
  }

  Widget _buildBodyView() {
    // ListView(
    //         controller: _scrollController,
    //         physics: const AlwaysScrollableScrollPhysics(
    //             parent: BouncingScrollPhysics()),
    //         shrinkWrap: false,
    //         children: const [
    //           FKProfileHeaderView(),
    //         ]),
    String imageName = 'profile_tips_lite.png';
    if (FKAppInfo.flavor == 'air') {
      imageName = 'profile_tips_air.png';
    }
    FKAppInfo.appName;
    return SingleChildScrollView(
      controller: _scrollController,
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      child: GestureDetector(
        onTap: () async {
          // final url = Uri.parse('https://www.flyert.com.cn/gourl-4731.html');
          // if (await canLaunchUrl(url)) {
          //   await launchUrl(
          //     url,
          //     mode: LaunchMode.externalApplication, // 强制使用外部浏览器
          //   );
          // } else {
          //   // throw '无法打开链接: $url';
          // }
          // FKRouteUtils.push(
          //     context,
          //     const FKCommonWebPage(
          //         url: 'https://www.flyert.com.cn/gourl-4731.html'));
        },
        child: Image.asset(
          FKEXString.assetsImagePath(imageName, type: 'other'),
          fit: BoxFit.fitWidth,
        ),
      ),
    );
  }

  PreferredSizeWidget _appBar() {
    List<String> leftList = const [
      // 'assets/images/profile/profile_scan.png',
    ];
    List<String> rightlist = const [
      // 'assets/images/profile/ori_profile_night_selected.png',
      'assets/images/profile/profile_setting.png',
      // 'assets/images/profile/profile_remainder.png'
    ];
    return FKNavigationBar(
      title: Consumer<FKProfileTitleVM>(builder: (ctx, vm, child) {
        return Text(
          vm.title,
          style: const TextStyle(
              fontSize: FkFont.navigationBarFontSize,
              fontWeight: FkFont.boldFontWeight,
              color: FKColor.blackColor),
        );
      }),
      leftlist: leftList,
      rightlist: rightlist,
      leftAction: (value) {
        _leftNavBarAction(value);
      },
      rightAction: (value) {
        _rightNavBarAction(value);
      },
    );
  }

  void _onPageVisibaledChange(VisibilityInfo info) {
    // if (info.visibleFraction == 1) {
    //   FKPrint.debug('profile-page is appeared');
    // } else {
    //   FKPrint.debug('profile-page is disappeared');
    // }
  }

  void _leftNavBarAction(int index) {}

  void _rightNavBarAction(int index) {
    // FKRouteUtils.push(context, const FKTestPage());
    FKRouteUtils.push(context, const FKSettingPage());
  }

  void _scrollViewDidScroll() {
    _titleVM.updateProfileTitleWithOffset(_scrollController.offset);
  }
}
