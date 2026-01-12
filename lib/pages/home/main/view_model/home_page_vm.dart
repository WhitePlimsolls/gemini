import 'dart:math';

import 'package:flyert/core/constants/fk_string.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/ad_model.dart';
import 'package:flyert/core/shared/model/api_settings_model.dart';

import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/pages/home/main/model/home_tab_config.dart';

class FKHomeVM extends FKMultiBaseVm {
  FKHomeVM({super.requestDoneCallback});

  FKNetWorkingStatus bannerStatus = FKNetWorkingStatus.idle;
  List<FKAdModel>? bannerList;

  FKNetWorkingStatus diamondStatus = FKNetWorkingStatus.idle;
  List<FKHomeDiamondModel>? diamondList;

  FKNetWorkingStatus announcementStatus = FKNetWorkingStatus.idle;
  List<FKAdModel>? announcementList;

  FKNetWorkingStatus tabConfigStatus = FKNetWorkingStatus.idle;
  FKHomeTabConfigModel? tabConfigModel;

  @override
  List<FKNetWorkingStatus> childStatusList() {
    return [bannerStatus, diamondStatus, announcementStatus, tabConfigStatus];
  }

  @override
  List<Object?> childObjectList() {
    return [bannerList, diamondList, announcementList, tabConfigModel];
  }

  @override
  void startNetWorking() {
    getBannerList();
    getDiamondList();
    getAnnouncementList();
    getHomeTabConfig();
  }

  Future<void> getHomeTabConfig() async {
    if (tabConfigStatus == FKNetWorkingStatus.loading) {
      return;
    }
    tabConfigStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      tabConfigModel = await FKApiService.getHomeTabConfigData();
      tabConfigStatus = successStatusForValue(tabConfigModel);
      notifyListenersForChild();
    } catch (e) {
      tabConfigStatus = FKNetWorkingStatus.failed;
      notifyListenersForChild();
    }
  }

  Future<void> getAnnouncementList() async {
    if (announcementStatus == FKNetWorkingStatus.loading) {
      return;
    }
    announcementStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      final list = await FKApiService.getAdListWithType(
          FKConString.homeAnnouncementAdType);
      List<FKAdModel> dataList = [];
      if (list is List<FKAdModel>) {
        for (var ele in list) {
          if (ele.style == 'text') {
            dataList.add(ele);
          }
        }
      }
      if (dataList.length > 1) {
        final model = dataList[Random().nextInt(dataList.length)];
        //随机一个
        dataList = [model];
      }
      announcementList = dataList;
      announcementStatus = successStatusForValue(announcementList);
      notifyListenersForChild();
    } catch (e) {
      announcementStatus = FKNetWorkingStatus.failed;
      notifyListenersForChild();
    }
  }

  Future<void> getDiamondList() async {
    if (diamondStatus == FKNetWorkingStatus.loading) {
      return;
    }
    diamondStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      final model = await FKApiService.getApiSettingsData();
      diamondList = model?.diamondlist;
      diamondStatus = successStatusForValue(diamondList);
      notifyListenersForChild();
    } catch (e) {
      diamondStatus = FKNetWorkingStatus.failed;
      notifyListenersForChild();
    }
  }

  Future<void> getBannerList() async {
    if (bannerStatus == FKNetWorkingStatus.loading) {
      return;
    }
    bannerStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      bannerList =
          await FKApiService.getAdListWithType(FKConString.homeBannerAdType);
      bannerStatus = successStatusForValue(bannerList);
      notifyListenersForChild();
    } catch (e) {
      bannerStatus = FKNetWorkingStatus.failed;
      notifyListenersForChild();
    }
  }
}
