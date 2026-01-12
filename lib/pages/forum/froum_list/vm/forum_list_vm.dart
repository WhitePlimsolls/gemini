import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_model.dart';

class FKFroumListVM extends FKSingleBaseVm {
  final int? initFid;
  bool hasInited = false;

  FKFroumListVM({this.initFid});

  List<FKForumModel>? forumList;
  int selectedIndex = 0;

  @override
  void startNetWorking() async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;
    try {
      forumList = await FKApiService.getForumList();
      _initSelectedIndexIfNeed();
      status = successStatusForValue(forumList);
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }

  void _initSelectedIndexIfNeed() {
    if (forumList.fkIsEmpty()) {
      return;
    }
    if (initFid == null || initFid == 0 || hasInited) {
      return;
    }
    for (var ele in forumList!) {
      if (ele.fid == initFid!) {
        hasInited = true;
        selectedIndex = forumList!.indexOf(ele);
        break;
      }
    }
  }

  void changeSelectedIndex(int index) {
    if (selectedIndex == index) {
      return;
    }
    selectedIndex = index;
    notifyListeners();
  }
}
