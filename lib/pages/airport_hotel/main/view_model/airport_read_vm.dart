import 'dart:math';

import 'package:flyert/core/constants/fk_constant.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/ad_model.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';

class FKAirportReadVM extends FKMultiBaseVm {
  FKAirportReadVM({super.requestDoneCallback});

  FKNetWorkingStatus bannerStatus = FKNetWorkingStatus.idle;
  List<FKAdModel>? bannerList;

  FKNetWorkingStatus announcementStatus = FKNetWorkingStatus.idle;
  FKThreadModel? announcementThread;

  @override
  List<Object?> childObjectList() {
    return [bannerList, announcementThread];
  }

  @override
  List<FKNetWorkingStatus> childStatusList() {
    return [bannerStatus, announcementStatus];
  }

  @override
  void startNetWorking() {
    _getBannerData();
    _getAnnouncementData();
  }

  void _getBannerData() async {
    if (bannerStatus == FKNetWorkingStatus.loading) {
      return;
    }
    bannerStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      bannerList = await FKApiService.getAdListWithType('appforumbanner');
      bannerStatus = successStatusForValue(bannerList);
      notifyListenersForChild();
    } catch (e) {
      bannerStatus = FKNetWorkingStatus.failed;
      notifyListenersForChild();
    }
  }

  void _getAnnouncementData() async {
    if (announcementStatus == FKNetWorkingStatus.loading) {
      return;
    }
    announcementStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      final forumInfo = await FKApiService.getForumInfo(FkConstant.hotelFid);
      List<FKThreadModel> threadList = [];
      final newtopthreads = forumInfo?.newtopthreads;
      if (newtopthreads is List<FKThreadModel>) {
        threadList.addAll(newtopthreads);
      }
      final annlist = forumInfo?.annlist;
      if (annlist is List<FKThreadModel>) {
        threadList.addAll(annlist);
      }
      if (threadList.length > 1) {
        announcementThread = threadList[Random().nextInt(threadList.length)];
      } else {
        announcementThread = threadList.first;
      }
      announcementStatus = successStatusForValue(announcementThread);
      notifyListenersForChild();
    } catch (e) {
      announcementStatus = FKNetWorkingStatus.failed;
      notifyListenersForChild();
    }
  }
}
