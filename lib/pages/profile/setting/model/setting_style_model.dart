import 'dart:io';
import 'dart:math';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:path_provider/path_provider.dart';

enum FKSettingType {
  dark,
  font,
  language,
  simple,
  appicon,
  clearcache,

  notification,
  videoOptimization,
  imageOptimization,
  devicevisibility,

  recommended,
  rules,
  business,
  aboutus,

  privicylist,
  checkupdate,
}

class FKSettingStyleModel {
  FKSettingType? type;

  String? title;
  String? subtitle;

  String? desString;
  bool? switchValue;
  bool? hasArrow;

  FKSettingStyleModel({this.type});

  factory FKSettingStyleModel.fromType(FKSettingType type) {
    final model = FKSettingStyleModel(type: type);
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
        model.title = '清除缓存';
        model.hasArrow = true;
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
        model.title = '社区总则';
        model.hasArrow = true;
        break;
      case FKSettingType.business:
        model.title = '商务合作';
        model.hasArrow = true;
        break;
      case FKSettingType.aboutus:
        model.title = '关于我们';
        model.hasArrow = true;
        break;
      case FKSettingType.privicylist:
        model.title = '个人信息共享清单';
        model.hasArrow = true;
        break;
      case FKSettingType.checkupdate:
        model.title = '检查更新';
        model.hasArrow = true;
        break;
      default:
    }

    return model;
  }

  Future<void> getCacheSize() async {
    final cacheDir = await getTemporaryDirectory();
    // FKCacheImageView desString = '11.11M';
    int totalSize = 0;

    if (await cacheDir.exists()) {
      final List<FileSystemEntity> files = cacheDir.listSync(recursive: true);
      for (final file in files) {
        if (file is File) {
          totalSize += await file.length();
        }
      }
    }
    final size = formatSize(totalSize);
    desString = size;
  }

  String formatSize(int bytes) {
    if (bytes <= 0) return "0 KB";
    const suffixes = ["B", "KB", "MB", "GB"];
    int i = (log(bytes) / log(1024)).floor();
    return "${(bytes / pow(1024, i)).toStringAsFixed(2)} ${suffixes[i]}";
  }

  Future<void> clearCaches() async {
    // desString = '0.00M';
    try {
      // FKPrint.error('开始删除图片缓存');
      // bool res = await FKCacheImageView.clearDiskCachedImages();
      // FKPrint.error('图片缓存删除-$res');

      await Future.delayed(const Duration(milliseconds: 200));

      FKPrint.error('递归删除所有文件');
      final cacheDir = await getTemporaryDirectory();
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true); // 递归删除所有文件
      }
      FKPrint.error('删除所有文件完成');
    } catch (e) {
      FKPrint.error('清除缓存报错-$e');
    }
  }
}
