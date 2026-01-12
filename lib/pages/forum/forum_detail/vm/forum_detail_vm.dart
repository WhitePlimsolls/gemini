import 'package:flyert/core/network/api_data.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_info_model.dart';

class FKForumDetailVM extends FKSingleBaseVm {
  final int fid;
  FKForumDetailVM({required this.fid});

  FKForumInfoModel? forumInfo;

  String errorString = '';

  @override
  void startNetWorking() async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;

    try {
      forumInfo = await FKApiService.getForumInfo(fid);
      status = successStatusForValue(forumInfo);
    } catch (e) {
      if (e is FKApiError) {
        errorString = e.message;
      }
      status = FKNetWorkingStatus.failed;
    }
  }
}
