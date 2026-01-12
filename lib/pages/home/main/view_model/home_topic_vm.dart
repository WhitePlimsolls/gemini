import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';

class FKHomeTopicVM extends FKSingleBaseVm {
  final int ctid;
  FKHomeTopicVM({required this.ctid});

  int currentPage = 0;
  List<FKThreadModel> dataList = [];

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
      final data = await FKApiService.getHomeTopicList(ctid: ctid, page: page);
      currentPage = page;
      if (page == 1) {
        dataList = [];
      }
      if (data is List<FKThreadModel>) {
        dataList.addAll(data);
      }
      status = successStatusForValue(dataList);
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }
}
