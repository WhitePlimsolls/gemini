import 'dart:async';

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/vendor/platform.dart';
import 'package:flyert/core/wrappers/app_info.dart';
import 'package:flyert/core/wrappers/preferences.dart';
import 'package:flyert/pages/tab_bar/popup/popup_vm.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class FKAppVersionInfo {
  String? title;
  String? updates;

  String? version;
  String? uplink;
  bool? forceupdate;

  //judge
  bool? shouldShow;

  FKAppVersionInfo();
  factory FKAppVersionInfo.fromJson(Map<String, dynamic> json) {
    final model = FKAppVersionInfo();

    model.title = json.fkSafeString('title');
    model.updates = json.fkSafeString('updates');
    model.version = json.fkSafeString('version');
    model.uplink = json.fkSafeString('uplink');
    model.forceupdate = json.fkSafeBool('forceupdate');

    return model;
  }

  Future<void> judgeShouldUpdate() async {
    int current = convertAppVersionStringToInt(FKAppInfo.version);
    int service = convertAppVersionStringToInt(version ?? '');
    if (current >= service) {
      shouldShow = false;
      return;
    }
    if (forceupdate == true) {
      //是否是强制刷新
      shouldShow = true;
      return;
    }
    //是否提示了三次了已经
    final showTimes = await _getCurrentVersionShowTimes();
    if (showTimes >= 3) {
      shouldShow = false;
      return;
    }
    //当天显示了就不再显示
    bool isToday = await _getCurrentDayShowValue(isToday: true);
    if (isToday) {
      shouldShow = false;
      return;
    }
    shouldShow = true;
  }

  void saveValueAfterShow() async {
    //保存次数
    await _getCurrentVersionShowTimes(increaseSave: true);
    //保存当天显示
    await _getCurrentDayShowValue(saveToday: true);
  }

  Future<bool> _getCurrentDayShowValue(
      {bool isToday = false, bool saveToday = false}) async {
    String key = 'fk_update_last_day_${version ?? FKAppInfo.version}';

    String today = FKEXString.dateFormatDate(DateTime.now());
    bool result = false;
    if (isToday) {
      final value = await FKPreference.stringForKey(key) ?? '';
      result = today == value;
    }
    if (saveToday) {
      await FKPreference.setStringForKey(key, today);
    }
    return result;
  }

  Future<int> _getCurrentVersionShowTimes({bool increaseSave = false}) async {
    String alertTimeskey = 'fk_update_times_${version ?? FKAppInfo.version}';
    final showTimes = await FKPreference.intForKey(alertTimeskey) ?? 0;
    if (increaseSave) {
      await FKPreference.setIntForKey(alertTimeskey, showTimes + 1);
    }
    return showTimes;
  }

  static convertAppVersionStringToInt(String version) {
    int value = 0;
    if (version.contains('.')) {
      final list = version.split('.').reversed;
      for (int index = 0; index < list.length; index++) {
        String ele = list.elementAt(index);
        value += (int.tryParse(ele) ?? 0) * pow(100, index).toInt();
      }
    } else {
      value = int.tryParse(version) ?? 0;
    }
    return value;
  }

  Future<bool> gotoUpdate({required BuildContext ctx}) async {
    String packageName = FKAppInfo.packageName;
    String urlString = '';
    if (FKPlatform.isOhos) {
      urlString = 'https://appgallery.huawei.com/app/detail?id=$packageName';
    } else if (FKPlatform.isAndroid) {
      urlString = 'https://play.google.com/store/apps/details?id=$packageName';
    } else {
      lhyDebuger();
    }
    final serverLink = uplink;
    if (serverLink != null && serverLink.fkIsURLLink()) {
      urlString = serverLink;
    }
    final url = Uri.parse(urlString);
    final canLaunch = await canLaunchUrl(url);
    if (canLaunch) {
      bool success = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!success) {
        return false;
      }
    } else {
      if (ctx.mounted) {
        FKRouteUtils.push(ctx, FKCommonWebPage(url: urlString));
      } else {
        return false;
      }
    }
    if (ctx.mounted) {
      if (forceupdate == null || forceupdate == false) {
        ctx.read<FKPopupVM>().closeAppVersion();
      }
    }
    return true;
  }
}
