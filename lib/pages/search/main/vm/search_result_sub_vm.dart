import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/pages/search/main/model/search_thread_model.dart';

class FKSearchResultSubVM extends FKSingleBaseVm {
  final String type;
  final String kw;
  FKSearchResultSubVM({required this.type, required this.kw});

  List<FKSearchResultModel> list = [];
  int _page = 0;
  bool hasNext = false;

  @override
  void startNetWorking() {
    _getData(1);
  }

  @override
  void loadNextPage() {
    _getData(_page + 1);
  }

  void _getData(int page) async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;

    try {
      final res =
          await FKApiService.searchResult(kw: kw, type: 'thread', page: page);
      final dataList = res.list;
      _page = page;
      hasNext = res.hasNext;
      if (page == 1) {
        list = [];
      }
      if (dataList != null && dataList.isNotEmpty) {
        list.addAll(dataList);
      }
      status = successStatusForValue(list);
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }
}
