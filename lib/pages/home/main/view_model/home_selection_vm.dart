import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';

class FKHomeSelectionVM extends FKSingleBaseVm {
  int currentPage = 0;
  List<dynamic> dataList = [];

  @override
  void startNetWorking() async {
    _getDataListForPage(1);
  }

  @override
  void loadNextPage() {
    _getDataListForPage(currentPage + 1);
  }

  void _getDataListForPage(int page) async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;
    try {
      final data = await FKApiService.getHomeSlectionList(page);
      currentPage = page;
      if (page == 1) {
        dataList = [];
      }
      if (data is List<dynamic>) {
        dataList.addAll(data);
      }
      status = successStatusForValue(dataList);
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }
}
