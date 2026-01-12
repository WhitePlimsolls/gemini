import 'dart:math';

import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/extensions/string_extension.dart';

class FKTopicModel {
  int? ctid;
  int? uid;
  String? username;
  String? avatar;
  //ctname
  String? name;
  String? desc;
  String? awarddesc;
  String? type;

  int? follownum;
  int? threadnum;
  int? commentnum;
  int? views;
  int? users;
  int? permission;

  String? keyword;

  int? dailytype;
  int? dailydate;

  int? startdate;
  int? enddate;
  int? lastupdate;

  String? xiaobianzhu;

  String? picname;
  String? picpopup;

  int? informtype;

  FKTopicModel({
    this.ctid,
    this.uid,
    this.username,
    this.avatar,
    //ctname
    this.name,
    this.desc,
    this.awarddesc,
    this.type,
    this.follownum,
    this.threadnum,
    this.commentnum,
    this.views,
    this.users,
    this.permission,
    this.keyword,
    this.dailytype,
    this.dailydate,
    this.startdate,
    this.enddate,
    this.lastupdate,
    this.xiaobianzhu,
    this.picname,
    this.picpopup,
    this.informtype,
  });

  factory FKTopicModel.fromJson(Map<String, dynamic> json) {
    var picName = json.fkSafeString('picname');
    if (picName != null) {
      picName = FKEXString.fixImageUrlIfNeed(picName);
    }

    return FKTopicModel(
      ctid: json.fkSafeInt('ctid'),
      uid: json.fkSafeInt('uid'),
      username: json.fkSafeString('username'),
      avatar: json.fkSafeString('avatar'),
      name: json.fkSafeString('name') ?? json.fkSafeString('ctname'),
      follownum: json.fkSafeInt('follownum'),
      threadnum: json.fkSafeInt('threadnum'),
      commentnum: json.fkSafeInt('commentnum'),
      views: json.fkSafeInt('views'),
      users: json.fkSafeInt('users'),
      desc: json.fkSafeString('desc'),
      awarddesc: json.fkSafeString('awarddesc'),
      picname: picName,
      picpopup: json.fkSafeString('picpopup'),
      type: json.fkSafeString('type'),
      permission: json.fkSafeInt('permission'),
      keyword: json.fkSafeString('keyword'),
      dailytype: json.fkSafeInt('dailytype'),
      dailydate: json.fkSafeInt('dailydate'),
      startdate: json.fkSafeInt('startdate'),
      enddate: json.fkSafeInt('enddate'),
      lastupdate: json.fkSafeInt('lastupdate'),
      xiaobianzhu: json.fkSafeString('xiaobianzhu'),
      informtype: json.fkSafeInt('informtype'),
    );
  }
}
