import 'package:flyert/core/extensions/object_extension.dart';

class FKApiSettingsModel {
  String? share;
  String? sharedomain;
  String? hongbao;
  String? welquanscore;
  String? welquandisplaytime;
  String? threadshare;
  String? threadshareurl;
  String? apppostcollection;

  List<FKHomeDiamondModel>? diamondlist;
  List<FKFlyertZhunXiang>? zhunxianglist;

  FKApiSettingsModel({
    this.share,
    this.sharedomain,
    this.hongbao,
    this.welquanscore,
    this.welquandisplaytime,
    this.threadshare,
    this.threadshareurl,
    this.apppostcollection,
    this.zhunxianglist,
    this.diamondlist,
  });

  factory FKApiSettingsModel.fromJson(Map<String, dynamic> json) =>
      FKApiSettingsModel(
          share: json.fkSafeString("share"),
          sharedomain: json.fkSafeString("sharedomain"),
          hongbao: json.fkSafeString("hongbao"),
          welquanscore: json.fkSafeString("welquanscore"),
          welquandisplaytime: json.fkSafeString("welquandisplaytime"),
          threadshare: json.fkSafeString("threadshare"),
          threadshareurl: json.fkSafeString("threadshareurl"),
          apppostcollection: json.fkSafeString("apppostcollection"),
          zhunxianglist:
              FKFlyertZhunXiang.fromList(json.fkSafeList('newtodolist')),
          diamondlist:
              FKHomeDiamondModel.fromList(json.fkSafeList('diamondlist')));
}

class FKHomeDiamondModel {
  int? id;
  String? title;
  String? imageurl;
  String? hoticon;
  String? url;
  bool? hot;

  FKHomeDiamondModel({
    this.id,
    this.title,
    this.imageurl,
    this.hoticon,
    this.url,
    this.hot,
  });

  factory FKHomeDiamondModel.fromJson(Map<String, dynamic> json) =>
      FKHomeDiamondModel(
        id: json.fkSafeInt('id'),
        title: json.fkSafeString('title'),
        imageurl: json.fkSafeString('imageurl'),
        hoticon: json.fkSafeString('hoticon'),
        url: json.fkSafeString('url'),
        hot: json.fkSafeBool('hot'),
      );

  static List<FKHomeDiamondModel>? fromList(List<dynamic>? list) {
    if (list is List<dynamic>) {
      List<FKHomeDiamondModel> res = [];
      for (var ele in list) {
        if (ele is Map<String, dynamic>) {
          res.add(FKHomeDiamondModel.fromJson(ele));
        }
      }
      return res;
    }
    return null;
  }
}

class FKFlyertZhunXiang {
  int? id;
  String? title;
  String? imageurl;
  String? nighturl;
  String? url;

  FKFlyertZhunXiang({
    this.id,
    this.title,
    this.imageurl,
    this.nighturl,
    this.url,
  });

  factory FKFlyertZhunXiang.fromJson(Map<String, dynamic> json) =>
      FKFlyertZhunXiang(
        id: json.fkSafeInt('id'),
        title: json.fkSafeString('title'),
        imageurl: json.fkSafeString('imageurl'),
        nighturl: json.fkSafeString('nighturl'),
        url: json.fkSafeString('url'),
      );

  static List<FKFlyertZhunXiang>? fromList(List<dynamic>? list) {
    if (list is List<dynamic>) {
      List<FKFlyertZhunXiang> res = [];
      for (var ele in list) {
        if (ele is Map<String, dynamic>) {
          res.add(FKFlyertZhunXiang.fromJson(ele));
        }
      }
      return res;
    }
    return null;
  }
}
