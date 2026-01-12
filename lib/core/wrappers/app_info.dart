import 'dart:developer';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/vendor/platform.dart';

import 'package:package_info_plus/package_info_plus.dart';

class FKAppInfo {
  static String appName = '';
  //identify
  static String packageName = '';
  static String version = '';
  static String buildNumber = '';
  static String installerStore = '';
  static String buildSignature = '';
  //nova 13
  static String deviceName = '';
  // openharm  Android 13或者 iOS 12等
  static String osVersion = '';
  // channel from --dart-define
  static String channel = '';

  static String flavor = '';

  static double screenScale = 1.0;

  static Future<void> init() async {
    await _initPackageInfo();
    channel = const String.fromEnvironment('channel');
    flavor = await getFlavor();
    FKPrint.error('channel-$channel');
    FKPrint.error('flavor-$flavor');

    await _initDeviceInfo();
  }

  static Future<PackageInfo> _initPackageInfo() async {
    screenScale =
        WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;

    final info = await PackageInfo.fromPlatform();

    appName = info.appName;
    packageName = info.packageName;
    version = info.version;
    buildNumber = info.buildNumber;
    installerStore = info.installerStore ?? 'unknow';
    buildSignature = info.buildSignature;

    // FKPrint.error('''
    // info
    // appName-$appName
    // packageName-$packageName
    // version-$version
    // buildNumber-$buildNumber
    // installerStore-$installerStore
    // buildSignature-$buildSignature
    // ''');

    return info;
  }

  static const platform = MethodChannel('flavor_channel');

  static Future<String> getFlavor() async {
    try {
      final String flavor = await platform.invokeMethod('getFlavor');
      return flavor;
    } catch (e) {
      return "unknown";
    }
  }

  static Future<void> _initDeviceInfo() async {
    final info = await DeviceInfoPlugin().deviceInfo;

    if (info is OhosDeviceInfo) {
      lhyDebuger();
      deviceName = info.marketName ?? 'unknow';
      osVersion = info.osFullName ?? 'unknow';
    } else if (info is IosDeviceInfo) {
      lhyDebuger();
      deviceName = info.name;
      osVersion = info.systemVersion;
    } else if (info is AndroidDeviceInfo) {
      deviceName = '${info.brand} ${info.device}';
      var os = info.version.baseOS;
      if (os == null || os.isEmpty) {
        os = 'Android';
      }
      osVersion = '$os ${info.version.release}';
      // FKForum/1.0.0 (Redmi gold; ohos Android 13; Scale/2.75)
      //FKForum/7.59.1.debug (iPhone 15 Pro Max; iOS 18.1; Scale/3.00)
    } else {
      lhyDebuger();
    }
    //FKForum/7.59.1.debug (iPhone 15 Pro Max; iOS 18.1; Scale/3.00)
    // {data: {deviceType: phone, manufacture: HUAWEI, brand: HUAWEI, marketName: nova 13, productSeries: BLK, productModel: BLK-AL80, softwareModel: BLK-AL80, hardwareModel: EQWM, hardwareProfile: default, bootloaderVersion: bootloader, abiList: arm64-v8a, securityPatchTag: 2024/12/01, displayVersion: BLK-AL80 5.0.0.106(SP2C00E106R5P6), incrementalVersion: default, osReleaseType: Release, osFullName: OpenHarmony-5.0.2.301, majorVersion: 5, seniorVersion: 0, featureVersion: 2, buildVersion: 301, sdkApiVersion: 14, firstApiVersion: 1, versionId: phone/HUAWEI/HUAWEI/BLK/OpenHarmony-5.0.2.301/BLK-AL80/BLK-AL80/14/default/default, buildType: default, buildUser: default, buildHost: default, buildTime: default, buildRootHash: default, distributionOSName: HarmonyOS, distributionOSVersion: 5.0.0, distributionOSApiVersion: 50002, distributionOSReleaseType: Release, ODID: 83ff8bce-6706-9393-8d4c-00569118d062}}
    // BaseDeviceInfo{data: {systemName: iOS, isPhysicalDevice: true, utsname: {release: 24.1.0, sysname: Darwin, nodename: localhost, machine: iPhone16,2, version: Darwin Kernel Version 24.1.0: Mon Oct  7 21:12:29 PDT 2024; root:xnu-11215.42.1~1/RELEASE_ARM64_T8122}, model: iPhone, localizedModel: iPhone, systemVersion: 18.1, name: iPhone, identifierForVendor: 2B952903-EAB0-48F7-B7B9-A2D329C8F30F}}
    // FKPrint.error('$info');
  }
}
