import 'package:flutter/material.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/model/app_version_info.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/vendor/platform.dart';
import 'package:flyert/core/wrappers/app_info.dart';
import 'package:flyert/core/wrappers/connectivity.dart';
import 'package:flyert/pages/tab_bar/popup/popup_vm.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class FKPopupView extends StatefulWidget {
  const FKPopupView({super.key});

  @override
  State<FKPopupView> createState() => _FKPopupViewState();
}

class _FKPopupViewState extends State<FKPopupView> {
  @override
  Widget build(BuildContext context) {
    return Selector<FKPopupVM, FKNetWorkingStatus>(builder: (ctx, status, _) {
      if (status == FKNetWorkingStatus.successValid) {
        final model = ctx.read<FKPopupVM>().appInfoModel;
        if (model != null && model.shouldShow == true) {
          return _appUpdateAlert(model);
        }
      }
      return const SizedBox.shrink();
    }, selector: (ctx, vm) {
      return vm.versionStatus;
    });
  }

  Widget _appUpdateAlert(FKAppVersionInfo model) {
    Widget view = _buildUpdateContent(model);
    view = Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap: () {
          if (model.forceupdate ?? false) {
            return;
          }
          context.read<FKPopupVM>().closeAppVersion();
        },
        child: Container(
          color: Colors.black.withOpacity(0.6),
          child: Center(
            child: view,
          ),
        ),
      ),
    );
    return view;
  }

  Widget _buildUpdateContent(FKAppVersionInfo model) {
    Widget view = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          height: 35,
        ),
        GestureDetector(
          onTap: () {},
          child: Container(
            decoration: BoxDecoration(
              color: FKColor.whiteColor,
              borderRadius: BorderRadius.circular(8),
            ),
            width: 303,
            child: Column(
              children: [
                const SizedBox(
                  height: 61,
                ),
                Text.rich(TextSpan(children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.top,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 1, right: 5),
                      child: Selector<FKNetConnectivity, FKNetStatus>(
                        builder: (ctx, status, _) {
                          final img = status == FKNetStatus.wifi
                              ? 'wifi.png'
                              : 'wifi-off.png';
                          final path =
                              FKEXString.assetsImagePath(img, type: 'other');
                          return Image.asset(
                            path,
                            height: 14,
                          );
                        },
                        selector: (ctx, vm) {
                          return vm.netStatus;
                        },
                      ),
                    ),
                  ),
                  TextSpan(
                      text: model.title ?? '',
                      style: const TextStyle(
                        color: FKColor.blackColor,
                        fontSize: 18,
                        fontWeight: FkFont.boldFontWeight,
                      ))
                ])),
                const SizedBox(
                  height: 9,
                ),
                const Text(
                  '  99%的飞客已更新，就等您哟！',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FkFont.normalFontWeight,
                    color: Color.fromRGBO(93, 144, 211, 1),
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                Container(
                  constraints: const BoxConstraints(
                    maxHeight: 150,
                  ),
                  padding: const EdgeInsets.only(
                      top: 5,
                      left: FKSize.commonEdge,
                      right: FKSize.commonEdge,
                      bottom: 10),
                  child: SingleChildScrollView(
                    child: Text(
                      model.updates ?? '',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FkFont.normalFontWeight,
                        color: FKColor.blackColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                GestureDetector(
                  onTap: () async {
                    await model.gotoUpdate(ctx: context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft, // 渐变起点
                        end: Alignment.bottomRight, // 渐变终点
                        colors: [
                          Color.fromRGBO(0, 153, 248, 1),
                          Color.fromRGBO(0, 96, 238, 1),
                        ], // 渐变色列表
                      ),
                    ),
                    width: 200,
                    height: 44,
                    child: const Center(
                      child: Text(
                        '立即更新',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FkFont.normalFontWeight,
                          color: FKColor.whiteColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        )
      ],
    );
    List<Widget> stacks = [
      view,
      Positioned(
        left: 0,
        right: 0,
        child: IgnorePointer(
          child: Image.asset(
            FKEXString.assetsImagePath('update_rocket.png', type: 'other'),
            width: 129,
            height: 96,
          ),
        ),
      ),
    ];
    if ((model.forceupdate ?? false) == false) {
      stacks.add(Positioned(
          top: 0,
          right: 0,
          child: Image.asset(
            FKEXString.assetsImagePath('update_close.png', type: 'func'),
            width: 24,
            height: 24,
          )));
    }
    return Stack(
      children: stacks,
    );
  }
}
