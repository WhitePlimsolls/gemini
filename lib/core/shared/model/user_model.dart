import 'package:flyert/core/extensions/object_extension.dart';

class FKUserModel {
  int? uid;
  String? avatar;
  String? name;
  FKUserModel({
    this.uid,
    this.avatar,
    this.name,
  });
  factory FKUserModel.fromJson(Map<String, dynamic> json) {
    final model = FKUserModel(
      uid: json.fkSafeInt('uid'),
      avatar: json.fkSafeString('avatar'),
      name: json.fkSafeString('name'),
    );
    return model;
  }
}
