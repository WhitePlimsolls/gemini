import 'package:flyert/core/shared/model/thread_model.dart';

class FKForumTypeModel {
  ///全部-1 热门-2 好文-3
  int fid = 0;
  String name = '';
  bool related = false;
  bool isSubforum = false;

  List<FKThreadModel> dataList = [];
  String? verString;
  int page = 0;
}
