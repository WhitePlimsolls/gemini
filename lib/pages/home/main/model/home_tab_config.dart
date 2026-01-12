import 'package:flyert/core/extensions/object_extension.dart';

class FKHomeTabConfigModel {
  List<FKHomeSubTabModel> configList;

  FKHomeTabConfigModel({required this.configList});

  factory FKHomeTabConfigModel.fromJson(Map<String, dynamic>? json) {
    List<FKHomeSubTabModel> dataList = [];
    //每日精选
    dataList.add(FKHomeSubTabModel.fromType(FKHomeSubTabType.selection));

    //有奖互动
    final data = json.fkSafeList('data');
    FKHomeSubTabModel activityModel =
        FKHomeSubTabModel.fromType(FKHomeSubTabType.acitivity, data: data);
    if (activityModel.valid) {
      dataList.add(activityModel);
    }
    //发现品牌
    final diylistdata = json.fkSafeList('diylistdata');
    FKHomeSubTabModel brandModel =
        FKHomeSubTabModel.fromType(FKHomeSubTabType.brand, data: diylistdata);
    if (brandModel.valid) {
      dataList.add(brandModel);
    }
    //话题
    final collectdata = json.fkSafeList('collectdata');
    if (collectdata is List<dynamic>) {
      for (var ele in collectdata) {
        if (ele is Map<String, dynamic>) {
          final model =
              FKHomeSubTabModel.fromType(FKHomeSubTabType.topic, data: ele);
          if (model.valid) {
            dataList.add(model);
          }
        }
      }
    }
    return FKHomeTabConfigModel(configList: dataList);
  }
}

enum FKHomeSubTabType {
  //精选
  selection,
  //有奖活动 集合
  acitivity,
  //话题
  topic,
  //品牌
  brand,
}

class FKHomeSubTabModel {
  final FKHomeSubTabType type;
  final String title;
  bool valid;

  List<FKHomeTabTopicModel>? children;
  FKHomeTabTopicModel? model;

  FKHomeSubTabModel(
      {required this.type,
      required this.title,
      this.valid = false,
      this.children,
      this.model});

  factory FKHomeSubTabModel.fromType(FKHomeSubTabType type, {dynamic data}) {
    if (type == FKHomeSubTabType.selection) {
      return FKHomeSubTabModel(type: type, title: '24小时', valid: true);
    }
    if (type == FKHomeSubTabType.acitivity) {
      var children = FKHomeTabTopicModel.fromList(data);
      bool valid = children != null && children.isNotEmpty;
      String title = '有奖互动';
      if (valid) {
        if (!children.first.homeparentname.fkIsEmpty()) {
          title = children.first.homeparentname ?? title;
        } else if (children.length == 1) {
          title = children.first.ctname ?? title;
        }
      }

      return FKHomeSubTabModel(
        type: type,
        title: title,
        valid: valid,
        children: children,
      );
    }
    if (type == FKHomeSubTabType.topic) {
      FKHomeTabTopicModel? model;
      if (data is Map<String, dynamic>) {
        model = FKHomeTabTopicModel.fromJson(data);
      }
      String title = model?.ctname ?? '话题';
      bool valid = model != null &&
          model.ctid != null &&
          model.ctid! > 0 &&
          !model.ctname.fkIsEmpty();
      return FKHomeSubTabModel(
        type: type,
        title: title,
        valid: valid,
        model: model,
      );
    }
    if (type == FKHomeSubTabType.brand) {
      return FKHomeSubTabModel(
        type: type,
        title: '发现品牌',
      );
    }

    return FKHomeSubTabModel(type: type, title: 'default');
  }
}

class FKHomeTabTopicModel {
  int? ctid;
  String? ctname;
  String? shortdesc;
  String? homeparentname;
  String? homeicon;

  FKHomeTabTopicModel({
    this.ctid,
    this.ctname,
    this.shortdesc,
    this.homeparentname,
    this.homeicon,
  });
  factory FKHomeTabTopicModel.fromJson(Map<String, dynamic> json) {
    return FKHomeTabTopicModel(
      ctid: json.fkSafeInt('ctid'),
      ctname: json.fkSafeString('ctname'),
      shortdesc: json.fkSafeString('shortdesc'),
      homeparentname: json.fkSafeString('homeparentname'),
      homeicon: json.fkSafeString('homeicon'),
    );
  }
  static List<FKHomeTabTopicModel>? fromList(List<dynamic>? list) {
    if (list is List<dynamic>) {
      List<FKHomeTabTopicModel> dataList = [];
      for (var ele in list) {
        if (ele is Map<String, dynamic>) {
          dataList.add(FKHomeTabTopicModel.fromJson(ele));
        }
      }
      return dataList;
    }
    return null;
  }
}
