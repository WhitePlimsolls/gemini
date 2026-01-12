import 'package:flyert/core/extensions/object_extension.dart';

class FKAdModel {
  int? id;

  String? title;
  String? dbtitle;
  String? paraTitle;

  String? imgPath;
  String? url;
  String? videourl;
  String? backgroundurl;

  String? imageurl;
  String? image2url;
  String? image3url;

  String? avatar;
  int? authorid;
  String? author;
  int? views;
  int? flowers;
  int? replies;

  String? apptemplatetype;
  String? apptemplateid;
  String? pvtrackcode;
  String? clicklink;
  String? impressionlink;

  String? style;
  String? adtype;
  String? adhtml;

  int? starttime;
  int? endtime;

  int? maxdailyview;
  int? clickedviews;
  int? maxview;
  List<dynamic>? fids;

  String? homeicon;

  bool? isAd;

  FKAdModel(
      {this.id,
      this.title,
      this.dbtitle,
      this.paraTitle,
      this.imgPath,
      this.url,
      this.videourl,
      this.backgroundurl,
      this.imageurl,
      this.image2url,
      this.image3url,
      this.avatar,
      this.author,
      this.authorid,
      this.views,
      this.flowers,
      this.replies,
      this.apptemplatetype,
      this.apptemplateid,
      this.pvtrackcode,
      this.clicklink,
      this.impressionlink,
      this.style,
      this.adtype,
      this.adhtml,
      this.starttime,
      this.endtime,
      this.maxdailyview,
      this.clickedviews,
      this.maxview,
      this.fids,
      this.isAd,
      this.homeicon});

  factory FKAdModel.fromJson(Map<String, dynamic> jsonMap) {
    final model = FKAdModel(
      id: jsonMap.fkSafeInt('id'),
      title: jsonMap.fkSafeNoHtmlString('title'),
      dbtitle: jsonMap.fkSafeNoHtmlString('dbtitle'),
      imgPath: jsonMap.fkSafeString('img_path'),
      url: jsonMap.fkSafeString('url'),
      videourl: jsonMap.fkSafeString('videourl'),
      backgroundurl: jsonMap.fkSafeString('backgroundurl'),
      imageurl: jsonMap.fkSafeString('imageurl'),
      image2url: jsonMap.fkSafeString('image2url'),
      image3url: jsonMap.fkSafeString('image3url'),
      avatar: jsonMap.fkSafeString('avatar'),
      author: jsonMap.fkSafeString('author'),
      authorid: jsonMap.fkSafeInt('authorid'),
      views: jsonMap.fkSafeInt('views'),
      flowers: jsonMap.fkSafeInt('flowers'),
      replies: jsonMap.fkSafeInt('replies'),
      apptemplatetype: jsonMap.fkSafeString('apptemplatetype'),
      apptemplateid: jsonMap.fkSafeString('apptemplateid'),
      pvtrackcode: jsonMap.fkSafeString('pvtrackcode'),
      clicklink: jsonMap.fkSafeString('clicklink'),
      impressionlink: jsonMap.fkSafeString('impressionlink'),
      style: jsonMap.fkSafeString('style'),
      adtype: jsonMap.fkSafeString('adtype'),
      adhtml: jsonMap.fkSafeString('adhtml'),
      starttime: jsonMap.fkSafeInt('starttime'),
      endtime: jsonMap.fkSafeInt('endtime'),
      maxdailyview: jsonMap.fkSafeInt('maxdailyview'),
      clickedviews: jsonMap.fkSafeInt('clickedviews'),
      maxview: jsonMap.fkSafeInt('maxview'),
      fids: null,
      homeicon: jsonMap.fkSafeString('homeicon'),
    );
    final params = jsonMap.fkSafeMap('params');
    if (params != null) {
      model._updateForParams(params);
    }
    return model;
  }

  void _updateForParams(Map<String, dynamic> para) {
    isAd = para.fkSafeBool('isAd');
    String? tmpTitle = para.fkSafeString('campaignname');
    if (tmpTitle.fkIsEmpty()) {
      tmpTitle = para.fkSafeNoHtmlString('title');
    }
    paraTitle = tmpTitle;
  }

  static List<FKAdModel>? fromList(
    List<dynamic>? list, {
    bool? startTime,
    bool? endTime,
    bool? pv,
  }) {
    if (list is List<dynamic>) {
      var dataList = <FKAdModel>[];
      for (var ele in list) {
        if (ele is Map<String, dynamic>) {
          final model = FKAdModel.fromJson(ele);
          final style = model.style;
          if (style != null && style.contains('video')) {
            //过滤video
            continue;
          }
          //检查广告是否可用
          if (!FKAdModel.checkAdAvailabel(model.title)) {
            continue;
          }
          if (!FKAdModel.checkAdAvailabel(model.dbtitle)) {
            continue;
          }
          if (!FKAdModel.checkAdAvailabel(model.adhtml)) {
            continue;
          }
          if (model.checkAvailable(
              pv: pv, startTime: startTime, endTime: endTime)) {
            dataList.add(model);
          }
        }
      }
      return dataList;
    }
    return null;
  }

  static bool checkAdAvailabel(String? string) {
    if (string == null || string.isEmpty) {
      return true;
    }
    const xykKeys = [
      '银行',
      '银联',
      '信用卡',
      '招行',
      '农行',
      '交行',
      '汇丰',
      '浦发',
      '中信',
      '平安',
      '广发',
      '兴业'
    ];
    for (var key in xykKeys) {
      if (string.contains(key)) {
        return false;
      }
    }
    const others = ['竞拍', '选卡中心', '飞米', 'App下载'];
    for (var key in others) {
      if (string.contains(key)) {
        return false;
      }
    }
    return true;
  }

  bool checkAvailable({
    bool? startTime,
    bool? endTime,
    bool? pv,
  }) {
    final current = DateTime.now().millisecondsSinceEpoch / 1000;
    if (startTime ?? false) {
      if ((starttime ?? 0) > 0) {
        return (starttime ?? 0) < current;
      }
    }
    if (endTime ?? false) {
      if ((endtime ?? 0) > 0) {
        return (endtime ?? 0) > current;
      }
    }
    if (pv ?? false) {}
    return true;
  }

  String? commonImageUrl() {
    String? url = imgPath;
    if (url.fkIsEmpty()) {
      url = imageurl;
      if (url.fkIsEmpty()) {
        url = image2url;
        if (url.fkIsEmpty()) {
          url = image3url;
        }
      }
    }
    return url;
  }
}
