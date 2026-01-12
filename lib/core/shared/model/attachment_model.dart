import 'package:flyert/core/extensions/object_extension.dart';

class FKAttachmentModel {
  int? aid;
  int? tid;
  int? pid;
  int? filesize;
  double? kwidth;
  double? kheight;

  String? imageurl;

  FKAttachmentModel({
    this.aid,
    this.tid,
    this.pid,
    this.filesize,
    this.kwidth,
    this.kheight,
    this.imageurl,
  });

  factory FKAttachmentModel.fromJson(Map<String, dynamic> json) {
    return FKAttachmentModel(
      aid: json.fkSafeInt('aid'),
      tid: json.fkSafeInt('tid'),
      pid: json.fkSafeInt('pid'),
      filesize: json.fkSafeInt('filesize'),
      kwidth: json.fkSafeDouble('kwidth'),
      kheight: json.fkSafeDouble('kheight'),
      imageurl: json.fkSafeString('imageurl') ?? json.fkSafeString('kimageurl'),
    );
  }

  static List<FKAttachmentModel>? fromList(List<dynamic>? list) {
    if (list is List<dynamic>) {
      List<FKAttachmentModel> dataList = [];
      for (var ele in list) {
        if (ele is Map<String, dynamic>) {
          final model = FKAttachmentModel.fromJson(ele);
          if (!model.imageurl.fkIsEmpty()) {
            dataList.add(model);
          }
        } else if (ele is String) {
          final model = FKAttachmentModel();
          model.imageurl = ele;
          dataList.add(model);
        }
      }
      return dataList;
    }
    return null;
  }
}
