import 'dart:math';

import 'package:flyert/core/constants/fk_constant.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/ad_model.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_model.dart';

class FKCreditcardReadVM extends FKMultiBaseVm {
  FKCreditcardReadVM({super.requestDoneCallback});

  FKNetWorkingStatus bannerStatus = FKNetWorkingStatus.idle;
  List<FKAdModel>? bannerList;

  FKNetWorkingStatus announcementStatus = FKNetWorkingStatus.idle;
  FKThreadModel? announcementThread;

  FKNetWorkingStatus forumStatus = FKNetWorkingStatus.idle;
  List<FKForumModel>? forumList;

  @override
  List<Object?> childObjectList() {
    return [bannerList, announcementThread, forumList];
  }

  @override
  List<FKNetWorkingStatus> childStatusList() {
    return [bannerStatus, announcementStatus, forumStatus];
  }

  @override
  void startNetWorking() {
    _getBannerData();
    _getAnnouncementData();
    _getForumData();
  }

  void _getBannerData() async {
    if (bannerStatus == FKNetWorkingStatus.loading) {
      return;
    }
    bannerStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      bannerList = await FKApiService.getAdListWithType('appcardbanner');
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

  void _getForumData() async {
    if (forumStatus == FKNetWorkingStatus.loading) {
      return;
    }
    forumStatus = FKNetWorkingStatus.loading;
    notifyListenersForChild();

    try {
      final res = await FKApiService.getForumList();
      List<FKForumModel>? subList;
      if (res is List<FKForumModel>) {
        for (var element in res) {
          if (element.fid == FkConstant.cardFid) {
            subList = element.subforums;
          }
          if (!subList.fkIsEmpty()) {
            forumList = subList;
            break;
          }
        }
      }
      forumStatus = successStatusForValue(forumList);
      notifyListenersForChild();
    } catch (e) {
      forumStatus = FKNetWorkingStatus.failed;
      notifyListenersForChild();
    }
  }
}
