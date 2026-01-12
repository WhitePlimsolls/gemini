import 'package:flyert/core/extensions/object_extension.dart';

class FKSearchResultModel {
  int? fid;
  int? tid;
  String? subject;
  // int? favtimes;
  // String? message;
  // String? author;
  // int? authorid;
  int? dbdateline;
  int? replies;
  int? flowers;
  String? forumname;

  //----------------

  FKSearchResultModel({
    this.fid,
    this.tid,
    this.subject,
    this.dbdateline,
    this.replies,
    this.flowers,
    this.forumname,
  });

  factory FKSearchResultModel.fromJson(Map<String, dynamic> json) {
    return FKSearchResultModel(
      fid: json.fkSafeInt('fid'),
      tid: json.fkSafeInt('tid'),
      dbdateline: json.fkSafeInt('dbdateline'),
      replies: json.fkSafeInt('replies'),
      flowers: json.fkSafeInt('flowers'),
      subject: json.fkSafeString('subject'),
      forumname: json.fkSafeString('forumname'),
    );
  }
}
