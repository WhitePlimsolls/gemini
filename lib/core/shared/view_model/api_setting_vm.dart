import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/api_settings_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';

class FKApiSettingVM extends FKSingleBaseVm {
  FKApiSettingsModel? apiSettingsModel;
  List<FKHomeDiamondModel>? diamondList;
  List<FKFlyertZhunXiang>? flyertZhunXiangList;

  @override
  void startNetWorking() async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;

    try {
      apiSettingsModel = await FKApiService.getApiSettingsData();
      diamondList = apiSettingsModel?.diamondlist;
      flyertZhunXiangList = apiSettingsModel?.zhunxianglist;
      status = successStatusForValue(apiSettingsModel);
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }
}
