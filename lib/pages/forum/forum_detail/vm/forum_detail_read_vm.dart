import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/global_list_sort_vm.dart';
import 'package:flyert/pages/forum/forum_detail/model/forum_type_model.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_info_model.dart';

class FKForumDetailReadVM extends FKSingleBaseVm {
  final FKForumInfoModel forumInfo;

  List<dynamic> showList = [];

  List<dynamic> _topList = [];
  bool unFold = false;
  late FKForumTypeModel currentType;

  String orderby = FKGlobalListSortVM.replySort;

  int refreshTag = 0;

  FKForumDetailReadVM({required this.forumInfo}) {
    var model = forumInfo.subTypes?.first;
    if (model == null) {
      model = FKForumTypeModel();
      model.fid = -1;
      model.name = '全部';
    }
    currentType = model;
    _refreshTopList(false);
  }

  @override
  Future<void> startNetWorking() async {
    return await _getDataForPage(1, currentType);
  }

  @override
  Future<void> loadNextPage() async {
    return await _getDataForPage(currentType.page + 1, currentType);
  }

  void changeFold() {
    _refreshTopList(!unFold);
    _refreshShowList(currentType);
    refreshTag += 1;
    notifyListeners();
  }

  Future<int> changeSlectedd(int index) async {
    final list = forumInfo.subTypes ?? [];
    final model = list.elementAtOrNull(index);
    if (model == null || status == FKNetWorkingStatus.loading) {
      return list.indexOf(currentType);
    }
    currentType = model;
    if (model.dataList.isEmpty) {
      await startNetWorking();
    } else {
      _refreshShowList(model);
      refreshTag += 1;
      notifyListeners();
    }
    return index;
  }

  Future<void> _getDataForPage(int page, FKForumTypeModel model) async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;

    try {
      int fid = forumInfo.fid ?? 0;
      String filter = '';
      int? digist;

      if (model.fid == -1) {
        filter = 'typeid';
      } else if (model.fid == -2) {
        filter = 'heat';
      } else if (model.fid == -3) {
        filter = 'digest';
        digist = 1;
      } else {
        filter = 'typeid';
      }
      int? typeid;
      int? subtypeid;
      int? relatedgroupid;
      if (model.isSubforum) {
        if (model.related) {
          relatedgroupid = model.fid;
        } else {
          subtypeid = model.fid;
        }
      } else {
        typeid = model.fid;
      }

      final res = await FKApiService.getForumThreadList(
        fid: fid,
        page: page,
        filter: filter,
        digist: digist,
        verString: model.verString,
        typeid: typeid,
        subtypeid: subtypeid,
        relatedgroupid: relatedgroupid,
        orderby: orderby,
      );
      model.page = page;
      model.verString = res.ver;
      if (page == 1) {
        model.dataList = [];
      }
      final list = res.list;
      if (list != null && list.isNotEmpty) {
        model.dataList.addAll(list);
      }
      _refreshShowList(model);
      status = successStatusForValue(model.dataList);
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }

  void _refreshShowList(FKForumTypeModel model) {
    if (model != currentType) {
      return;
    }
    List<dynamic> dataList = [];
    if (_topList.isNotEmpty) {
      dataList.addAll(_topList);
    }
    final titles = forumInfo.subTitles ?? [];
    if (titles.isNotEmpty) {
      dataList.add(titles);
    }

    if (model.dataList.isNotEmpty) {
      dataList.addAll(model.dataList);
    }
    showList = dataList;
  }

  void _refreshTopList(bool unfold) {
    final allData = forumInfo.topthreads ?? [];

    bool isUnFold = false;
    List<dynamic> list = [];
    if (allData.length > 4) {
      isUnFold = unfold;
      if (unfold) {
        list.addAll(allData);
      } else {
        final tmp = allData.sublist(0, 4);
        list.addAll(tmp);
      }
      list.add(unfold);
    } else {
      isUnFold = false;
      list.addAll(allData);
    }
    unFold = isUnFold;
    _topList = list;
  }
}
