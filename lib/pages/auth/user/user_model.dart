class UserModel {
  int? errorCode;
  String? errorMsg;

  UserModel({this.errorCode, this.errorMsg});

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        errorCode: json['errorCode'] as int?,
        errorMsg: json['errorMsg'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'errorCode': errorCode,
        'errorMsg': errorMsg,
      };
}
