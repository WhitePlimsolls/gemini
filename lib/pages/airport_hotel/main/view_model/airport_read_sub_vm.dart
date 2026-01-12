import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/global_list_sort_vm.dart';

enum FKAirportReadSubPageType {
  attention,
  all,
  hot,
  good,
}

class FKAirportReadSubVM extends FKSingleBaseVm {
  final String fid;
  final FKAirportReadSubPageType type;
  FKAirportReadSubVM({required this.type, required this.fid});

  int currentPage = 0;
  String? ver;
  List<FKThreadModel> dataList = [];
  String sortString = FKGlobalListSortVM.replySort;

  @override
  void startNetWorking() {
    _loadPageData(1);
  }

  @override
  void loadNextPage() {
    _loadPageData(currentPage + 1);
  }

  void _loadPageData(int page) async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;

    try {
      int fidNum = 0;
      String filter = '';
      int? digist;

      if (fid.contains('_')) {
        fidNum = int.tryParse(fid.split('_').first) ?? 0;
      } else {
        fidNum = int.tryParse(fid) ?? 0;
      }
      switch (type) {
        case FKAirportReadSubPageType.all:
          filter = 'typeid';
          break;
        case FKAirportReadSubPageType.hot:
          filter = 'heat';
          break;
        case FKAirportReadSubPageType.good:
          filter = 'digest';
          digist = 1;
          break;
        default:
          filter = 'typeid';
      }
      final res = await FKApiService.getForumThreadList(
        fid: fidNum,
        page: page,
        sum: fid,
        filter: filter,
        verString: ver,
        digist: digist,
        orderby: sortString,
      );
      ver = res.ver;
      currentPage = page;
      if (page == 1) {
        dataList = [];
      }
      final list = res.list;
      if (list is List<FKThreadModel>) {
        dataList.addAll(list);
      }
      status = successStatusForValue(dataList);
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }
}
