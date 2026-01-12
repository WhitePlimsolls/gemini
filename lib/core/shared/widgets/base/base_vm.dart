import 'package:flutter/material.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';

enum FKNetWorkingStatus {
  idle,
  loading,
  successValid,
  successEmpty,
  failed,
}

abstract class FKBaseVM extends ChangeNotifier {
  FKNetWorkingStatus _status = FKNetWorkingStatus.idle;
  FKNetWorkingStatus get status => _status;

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  set status(FKNetWorkingStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }

  FKNetWorkingStatus successStatusForValue(Object? object) {
    final isEmpty = object.fkIsEmpty();
    return isEmpty
        ? FKNetWorkingStatus.successEmpty
        : FKNetWorkingStatus.successValid;
  }

  void startNetWorking() {}
}

abstract class FKSingleBaseVm extends FKBaseVM {
  void loadNextPage() {}
}

abstract class FKMultiBaseVm extends FKBaseVM {
  final VoidCallback? requestDoneCallback;
  bool statusNeedDone = false;
  FKMultiBaseVm({this.requestDoneCallback});

  //子类所有数据请求状态
  List<FKNetWorkingStatus> childStatusList();

  ///子类所有数据结果列表
  List<Object?> childObjectList();
  //所有请求全部请求完成的回调

  bool hasValidData() {
    final childList = childObjectList();
    bool hasData = false;
    for (var ele in childList) {
      if (!ele.fkIsEmpty()) {
        hasData = true;
        break;
      }
    }
    return hasData;
  }

  //此种情况下，全部加载
  void notifyListenersForChild() {
    bool needDone = requestDoneCallback != null || statusNeedDone;
    var res = _judgeMainPageStatusWithChildList(childStatusList(),
        needDone: needDone);
    if (needDone && res.allDone == true) {
      requestDoneCallback?.call();
    }
    if (status == res.status) {
      notifyListeners();
      return;
    }
    status = res.status;
  }

  ({FKNetWorkingStatus status, bool? allDone})
      _judgeMainPageStatusWithChildList(List<FKNetWorkingStatus> list,
          {bool needDone = false}) {
    var status = FKNetWorkingStatus.idle;
    bool hasData = hasValidData();

    if (hasData) {
      //有值就是successValid
      status = FKNetWorkingStatus.successValid;
    }

    if (!needDone) {
      return (status: status, allDone: null);
    }

    bool hasIdle = false;
    bool hasLoading = false;
    // bool hasSuccessEmpty = false;
    bool hasSuccessValid = false;
    bool hasFailed = false;

    for (var ele in list) {
      if (ele == FKNetWorkingStatus.successValid) {
        hasSuccessValid = true;
      } else if (ele == FKNetWorkingStatus.idle) {
        hasIdle = true;
      } else if (ele == FKNetWorkingStatus.loading) {
        hasLoading = true;
      } else if (ele == FKNetWorkingStatus.successEmpty) {
      } else if (ele == FKNetWorkingStatus.failed) {
        hasFailed = true;
      }

      if (hasSuccessValid || hasData) {
        //success情况下 判断所有请求是否完成
        if (!needDone || hasLoading || hasIdle) {
          //没有完成
          break;
        }
      }
    }
    bool allDone = !hasIdle && !hasLoading;

    if (hasData || hasSuccessValid) {
      status = FKNetWorkingStatus.successValid;
    } else if (allDone && hasFailed) {
      status = FKNetWorkingStatus.failed;
    } else if (!hasIdle && !hasLoading && !hasSuccessValid && !hasFailed) {
      status = FKNetWorkingStatus.successEmpty;
    } else if (hasLoading) {
      status = FKNetWorkingStatus.loading;
    } else {
      status = FKNetWorkingStatus.loading;
    }

    if (!needDone) {
      return (status: status, allDone: null);
    }

    return (status: status, allDone: allDone);
  }
}
