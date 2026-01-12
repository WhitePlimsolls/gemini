import 'package:flyert/core/extensions/object_extension.dart';

class FKForumRankUserModel {
  int? uid;
  String? avatar;
  String? userName;

  bool? isModerator;
  bool? isGod;
  bool? isFan;
  int? followers;

  FKForumRankUserModel({
    this.uid,
    this.avatar,
    this.userName,
    this.isModerator,
    this.isGod,
    this.isFan,
    this.followers,
  });

  factory FKForumRankUserModel.fromJson(Map<String, dynamic> json) {
    return FKForumRankUserModel(
      uid: json.fkSafeInt('uid'),
      avatar: json.fkSafeString('avatar'),
      userName: json.fkSafeString('username'),
      isModerator: json.fkSafeBool('ismoderator'),
      isGod: json.fkSafeBool('isgod'),
      isFan: json.fkSafeBool('isfan'),
      followers: json.fkSafeInt('followers'),
    );
  }
}
