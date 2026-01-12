import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/pages/home/main/model/search_key_model.dart';

class FKHomeSearchKeyVM extends FKSingleBaseVm {
  List<FKHomeSearchKeyModel>? keywordList;
  List<FKHomeSearchKeyModel>? hotList;

  @override
  void startNetWorking() async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;
    try {
      final res = await FKApiService.getHomeSearchKeyList();
      keywordList = res.defaultList;
      status = successStatusForValue(keywordList);
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }
}
