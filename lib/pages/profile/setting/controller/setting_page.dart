import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/constants/fk_string.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/app_version_info.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/ios_alert.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/vendor/platform.dart';
import 'package:flyert/core/wrappers/app_info.dart';
import 'package:flyert/core/wrappers/connectivity.dart';
import 'package:flyert/core/wrappers/preferences.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/profile/setting/controller/about_us_page.dart';
import 'package:flyert/pages/profile/setting/controller/business_page.dart';
import 'package:flyert/pages/profile/setting/model/setting_style_model.dart';
import 'package:flyert/pages/profile/setting/view/app_update_view.dart';
import 'package:flyert/pages/profile/setting/vm/setting_vm.dart';
import 'package:flyert/pages/tab_bar/popup/popup_vm.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class FKSettingPage extends StatefulWidget {
  const FKSettingPage({super.key});

  @override
  State<FKSettingPage> createState() => _FKSettingPageState();
}

class _FKSettingPageState extends State<FKSettingPage> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) {
        return FKSettingVM()..startNetWorking();
      },
      child: Scaffold(
        appBar: const FKNavigationBar(
          title: Text('设置'),
        ),
        body: _buildContentView(),
      ),
    );
  }

  Widget _buildContentView() {
    Widget view =
        Selector<FKSettingVM, FKNetWorkingStatus>(builder: (ctx, status, _) {
      if (status != FKNetWorkingStatus.successValid) {
        return FKNetworkingLoadingView(status);
      }

      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemBuilder: (ctx, index) {
          return _buildItem(ctx, index);
        },
        itemCount: ctx.read<FKSettingVM>().list?.length ?? 0,
      );
    }, selector: (ctx, vm) {
      return vm.status;
    });
    return Container(
      color: FKColor.whiteColor,
      child: view,
    );
  }

  Widget _buildItem(BuildContext ctx, int index) {
    final model = ctx.read<FKSettingVM>().list?.elementAtOrNull(index);
    if (model == null) {
      return const SizedBox.shrink();
    }
    if (model is num) {
      return const ColoredBox(
        color: FKColor.graySeperatorBgColor,
        child: SizedBox(
          height: 10,
        ),
      );
    }
    if (model is FKSettingStyleModel) {
      List<Widget> rows = [
        Column(
          children: [
            Text(
              model.title ?? '',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FkFont.normalFontWeight,
                color: FKColor.blackColor,
              ),
            )
          ],
        ),
        const Spacer(),
      ];
      if (model.desString.fkIsNotEmpty()) {
        rows.add(Text(
          model.desString ?? '',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FkFont.normalFontWeight,
            color: FKColor.grayColor,
          ),
        ));
      }
      if (model.hasArrow == true) {
        rows.add(Image.asset(
          FKEXString.assetsImagePath('arrow_right.png', type: 'func'),
          width: 16,
          height: 16,
        ));
      }
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _actionWithModel(model);
        },
        child: Container(
          // decoration: BoxDecoration(
          //   border: Border.all(width: 1, color: FKColor.redColor),
          // ),
          padding: const EdgeInsets.only(
              top: 12,
              left: FKSize.commonEdge,
              bottom: 12,
              right: FKSize.commonEdge),
          child: Row(
            children: rows,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  void _actionWithModel(FKSettingStyleModel model) {
    final type = model.type;
    switch (type) {
      case FKSettingType.dark:
        break;
      case FKSettingType.font:
        break;
      case FKSettingType.language:
        break;
      case FKSettingType.simple:
        break;
      case FKSettingType.appicon:
        break;
      case FKSettingType.clearcache:
        showIOSActionSheet(context, titles: [
          '清除缓存',
        ], ontap: (value, cancel) async {
          if (!cancel && value != null) {
            FKToast.showLoadingToast(context);
            await model.clearCaches();
            FKToast.dismissToast();
            setState(() {
              model.desString = '0.00M';
            });
          }
        });
        break;
      case FKSettingType.notification:
        break;
      case FKSettingType.videoOptimization:
        break;
      case FKSettingType.imageOptimization:
        break;
      case FKSettingType.devicevisibility:
        break;
      case FKSettingType.recommended:
        break;
      case FKSettingType.rules:
        FKRouteUtils.push(
            context, const FKCommonWebPage(url: FKConString.rulesLink));
        break;
      case FKSettingType.business:
        FKRouteUtils.push(context, const FKBusinessPage());
        break;
      case FKSettingType.aboutus:
        FKRouteUtils.push(context, const FKAboutUsPage());
        break;
      case FKSettingType.privicylist:
        FKRouteUtils.push(
            context, const FKCommonWebPage(url: FKConString.infoListLink));
        break;
      case FKSettingType.checkupdate:
        _checkUpdate();
        break;
      default:
    }
  }

  void _checkUpdate() async {
    FKToast.showLoadingToast(context);

    try {
      final appInfoModel = await FKApiService.getAppVersionInfo();

      FKToast.dismissToast();
      if (appInfoModel != null) {
        int current =
            FKAppVersionInfo.convertAppVersionStringToInt(FKAppInfo.version);
        int service = FKAppVersionInfo.convertAppVersionStringToInt(
            appInfoModel.version ?? '');
        if (current < service) {
          appInfoModel.shouldShow = true;
        }
      }
      if (appInfoModel != null && appInfoModel.shouldShow == true) {
        if (!mounted) {
          return;
        }
        final alert = FKAppUpdateView(
          model: appInfoModel,
          onTap: (model, close) async {
            //action
            //close alert
            if (model.forceupdate != true) {
              Navigator.pop(context);
            }
            // context.read<FKPopupVM>().closeAppVersion();
            //goto update
            if (close) {
              return;
            }
            await model.gotoUpdate(ctx: context);
          },
        );
        showDialog(
          context: context,
          useSafeArea: false,
          builder: (ctx) {
            return alert;
          },
        );
      } else {
        if (mounted) {
          FKToast.showTextToast('暂无更新', context: context);
        }
      }
    } catch (e) {
      if (mounted) {
        FKToast.showTextToast('$e', context: context);
      }
    }
  }
}
