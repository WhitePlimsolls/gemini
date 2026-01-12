import 'package:flyert/core/extensions/object_extension.dart';

class FKForumModel {
  int? fid;
  int? parentfid;

  String? name;
  String? shortname;
  String? redirect;

  ///group、forum
  String? type;
  String? icon;

  String? description;
  String? shortdesc;

  int? todayposts;

  List<FKForumModel>? subforums;

  bool? isNew;

  FKForumModel({
    this.fid,
    this.parentfid,
    this.name,
    this.shortname,
    this.type,
    this.icon,
    this.subforums,
    this.description,
    this.shortdesc,
    this.todayposts,
    this.redirect,
  });
  factory FKForumModel.fromJson(Map<String, dynamic> json,
      {List<int>? newFids}) {
    return FKForumModel(
      fid: json.fkSafeInt('fid'),
      parentfid: json.fkSafeInt('parentfid'),
      name: json.fkSafeString('name'),
      shortname: json.fkSafeString('shortname'),
      type: json.fkSafeString('type'),
      icon: json.fkSafeString('icon'),
      subforums: _analysisSubforums(json, newFids: newFids),
      description: json.fkSafeString('description'),
      shortdesc: json.fkSafeString('shortdesc'),
      todayposts: json.fkSafeInt('todayposts'),
      redirect: json.fkSafeString('redirect'),
    );
  }

  static List<FKForumModel>? fromList(List<dynamic>? list,
      {List<int>? newFids}) {
    if (list is List<dynamic>) {
      var dataList = <FKForumModel>[];
      for (var ele in list) {
        if (ele is Map<String, dynamic>) {
          final model = FKForumModel.fromJson(ele, newFids: newFids);
          if (model.fid == null || model.fid! <= 0) {
            continue;
          }
          dataList.add(model);
        }
      }
      return dataList;
    }
    return null;
  }

  static List<FKForumModel>? _analysisSubforums(Map<String, dynamic> json,
      {List<int>? newFids}) {
    final subforums = json.fkSafeList('subforums');

    if (subforums is List<dynamic>) {
      var list = <FKForumModel>[];
      for (var item in subforums) {
        if (item is Map<String, dynamic>) {
          final model = FKForumModel.fromJson(item);
          if (model.fid != null && model.fid! > 0) {
            if (newFids?.contains(model.fid) == true) {
              model.isNew = true;
            }
          }
          //新手报到 集思广益
          if (model.fid == 315 || model.fid == 73) {
            continue;
          }
          list.add(model);
        }
      }
      return list;
    }
    return null;
  }
}
