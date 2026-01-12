import 'package:flutter/material.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/app_version_info.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/vendor/debug_print.dart';

class FKPopupVM extends ChangeNotifier {
  // dynamic _currentObj;
  // dynamic get currentObj => _currentObj;
  // set currentObj(dynamic value) {
  //   if (value == _currentObj) {
  //     return;
  //   }
  //   _currentObj = value;
  //   notifyListeners();
  // }

  // List<dynamic> showList = [];

  FKNetWorkingStatus versionStatus = FKNetWorkingStatus.idle;
  FKAppVersionInfo? appInfoModel;

  void closeAppVersion() {
    versionStatus = FKNetWorkingStatus.idle;
    notifyListeners();
    appInfoModel?.saveValueAfterShow();
    appInfoModel = null;
  }

  Future<void> getAppVersionsInfo() async {
    if (versionStatus == FKNetWorkingStatus.loading) {
      return;
    }
    versionStatus = FKNetWorkingStatus.loading;
    notifyListeners();

    try {
      appInfoModel = await FKApiService.getAppVersionInfo();
      await appInfoModel?.judgeShouldUpdate();
      versionStatus = FKNetWorkingStatus.successValid;
      notifyListeners();
    } catch (e) {
      versionStatus = FKNetWorkingStatus.failed;
      notifyListeners();
    }
  }

  // void _addShowObject(dynamic obj) {}
  // void checkShowList() {}
}
