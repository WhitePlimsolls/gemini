import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';

class FKHomeSelectionTopicModel {
  final int? ctid;
  final String? ctname;
  final int? dailydate;
  final int? threadnum;

  const FKHomeSelectionTopicModel(
      {this.ctid, this.ctname, this.dailydate, this.threadnum});

  factory FKHomeSelectionTopicModel.fromJson(Map<String, dynamic> json) {
    return FKHomeSelectionTopicModel(
        ctid: json.fkSafeInt('ctid'),
        ctname: json.fkSafeString('ctname'),
        dailydate: json.fkSafeInt('dailydate'),
        threadnum: json.fkSafeInt('threadnum'));
  }

  static List<dynamic>? homeSelectionListFromList(List<dynamic>? data) {
    if (data is List<dynamic>) {
      List<dynamic> dataList = [];
      for (var ele in data) {
        final subList = _fromSubElement(ele);
        if (!subList.fkIsEmpty()) {
          dataList.addAll(subList ?? []);
        }
      }
      return dataList;
    }
    return null;
  }

  static List<dynamic>? _fromSubElement(Map<String, dynamic>? data) {
    if (data is Map<String, dynamic>) {
      final model = FKHomeSelectionTopicModel.fromJson(data);
      if ((model.ctid ?? 0) > 0) {
        List<dynamic> dataList = [];
        dataList.add(model);
        final threadList =
            FKThreadModel.fromList(data.fkSafeList('threadlist'));
        if (!threadList.fkIsEmpty()) {
          dataList.addAll(threadList ?? []);
        }
        return dataList;
      }
    }
    return null;
  }
}
