import 'dart:ffi';

import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/wrappers/preferences.dart';
import 'package:flyert/pages/home/main/model/search_key_model.dart';

class FKSearchHistoryVM extends FKMultiBaseVm {
  FKNetWorkingStatus historyStatus = FKNetWorkingStatus.idle;
  List<String>? historyList;

  FKNetWorkingStatus recommendStatus = FKNetWorkingStatus.idle;
  List<FKHomeSearchKeyModel>? recommendList;

  @override
  List<Object?> childObjectList() {
    return [
      historyList,
      recommendList,
    ];
  }

  @override
  List<FKNetWorkingStatus> childStatusList() {
    return [historyStatus, recommendStatus];
  }

  @override
  void startNetWorking() {
    statusNeedDone = true;

    getHistoryData();
    getRecommendData();
  }

  void deleteHistData() async {
    bool res =
        await FKPreference.removeObjectForKey(FKPreference.searchHistory);
    if (!res) {
      return;
    }
    getHistoryData();
  }

  void insertHistData(String keyword) async {
    final list =
        await FKPreference.stringListForKey(FKPreference.searchHistory);
    List<String> resList = [];
    if (list != null && list.isNotEmpty) {
      resList.addAll(list);
    }
    if (resList.contains(keyword)) {
      resList.remove(keyword);
    }
    resList.insert(0, keyword);
    bool res = await FKPreference.setStringListForKey(
        FKPreference.searchHistory, resList);
    if (!res) {
      return;
    }
    getHistoryData();
  }

  void getHistoryData() async {
    if (historyStatus == FKNetWorkingStatus.loading) {
      return;
    }
    historyStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      historyList =
          await FKPreference.stringListForKey(FKPreference.searchHistory);
      historyStatus = successStatusForValue(historyList);
      notifyListenersForChild();
    } catch (e) {
      historyStatus = FKNetWorkingStatus.failed;
      notifyListenersForChild();
    }
  }

  void getRecommendData() async {
    if (recommendStatus == FKNetWorkingStatus.loading) {
      return;
    }
    recommendStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      final res = await FKApiService.getHomeSearchKeyList();
      recommendList = res.hotList;
      recommendStatus = successStatusForValue(recommendList);
      notifyListenersForChild();
    } catch (e) {
      recommendStatus = FKNetWorkingStatus.failed;
      notifyListenersForChild();
    }
  }
}
