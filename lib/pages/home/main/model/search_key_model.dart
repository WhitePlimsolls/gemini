import 'package:flyert/core/extensions/object_extension.dart';

class FKHomeSearchKeyModel {
  String? keyword;
  String? type;
  String? urlid;
  String? displaytitle;
  String? displaydesc;

  FKHomeSearchKeyModel({
    this.keyword,
    this.type,
    this.urlid,
    this.displaytitle,
    this.displaydesc,
  });

  factory FKHomeSearchKeyModel.fromJson(Map<String, dynamic> json) {
    return FKHomeSearchKeyModel(
      keyword: json.fkSafeString('keyword'),
      type: json.fkSafeString('type'),
      urlid: json.fkSafeString('url_id'),
      displaytitle: json.fkSafeString('display_title'),
      displaydesc: json.fkSafeString('display_desc'),
    );
  }

  static List<FKHomeSearchKeyModel>? fromList(List<dynamic>? list) {
    if (list is List<dynamic>) {
      var dataList = <FKHomeSearchKeyModel>[];
      for (var ele in list) {
        if (ele is Map<String, dynamic>) {
          final model = FKHomeSearchKeyModel.fromJson(ele);
          if (model.type == 'thread' || model.type == 'h5') {
            dataList.add(model);
          }
        }
      }
      return dataList;
    }
    return null;
  }
}
