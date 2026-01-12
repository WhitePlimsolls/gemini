import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/pages/profile/setting/model/setting_style_model.dart';

class FKSettingVM extends FKSingleBaseVm {
  List<dynamic>? list;

  @override
  void startNetWorking() async {
    //....

    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;

    try {
      List<dynamic> dataList = [];

      final clearCache = FKSettingStyleModel.fromType(FKSettingType.clearcache);
      await clearCache.getCacheSize();
      dataList.add(clearCache);
      dataList.add(10);

      //2
      final rules = FKSettingStyleModel.fromType(FKSettingType.rules);
      dataList.add(rules);
      final business = FKSettingStyleModel.fromType(FKSettingType.business);
      dataList.add(business);
      final aboutus = FKSettingStyleModel.fromType(FKSettingType.aboutus);
      dataList.add(aboutus);
      dataList.add(10);

      //3
      final privicylist =
          FKSettingStyleModel.fromType(FKSettingType.privicylist);
      dataList.add(privicylist);
      final checkupdate =
          FKSettingStyleModel.fromType(FKSettingType.checkupdate);
      dataList.add(checkupdate);

      list = dataList;
      status = successStatusForValue(list);
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }
}
