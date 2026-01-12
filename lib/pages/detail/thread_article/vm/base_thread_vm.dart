import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/wrappers/preferences.dart';
import 'package:flyert/core/wrappers/web_view/webview_controller.dart';
import 'package:flyert/pages/detail/thread_article/model/comment_model.dart';
import 'package:flyert/pages/detail/thread_article/view/detail_float_view.dart';
import 'package:flyert/pages/detail/thread_article/vm/detail_load_tool.dart';

class FKBaseThreadVM extends FKSingleBaseVm {
  final int tid;
  final FKThreadFloatController floatController;

  bool _hasNext = false;
  bool get hasNext => _hasNext;
  set hasNext(bool value) {
    if (_hasNext == value) {
      return;
    }
    _hasNext = value;
    notifyListeners();
  }

  //asc desc
  String _sortStr = '';
  String get sortStr => _sortStr;
  set sortStr(String value) {
    if (_sortStr == value) {
      return;
    }
    _sortStr = value;
    notifyListeners();
  }

  bool _zklz = false;
  bool get zklz => _zklz;
  set zklz(bool value) {
    if (value == _zklz) {
      return;
    }
    _zklz = value;
    notifyListeners();
  }

  int _totalreplies = 0;
  int get totalreplies => _totalreplies;
  set totalreplies(int value) {
    if (_totalreplies == value) {
      return;
    }
    _totalreplies = value;
    notifyListeners();
  }

  FKThreadModel? thread;

  int currentPage = 0;
  int totalPage = 0;
  FKWebViewController? webController;
  int offsetY = 0;

  List<FKCommentModel> commmentList = [];
  List<FKCommentModel> goodCommentList = [];
  String? apiMsg;

  FKBaseThreadVM({required this.tid, required this.floatController});

  //如果没有thread 会先获取thread数据
  Future<void> getThreadDataWithPage(int page,
      {String? sort, int? limitUid}) async {
    //初始化排序
    await _initSortIfNeed();

    //当初始化不是第一页的时候 修复回复页 无法第一时间获取 thread问题
    if (thread == null && page != 1) {
      final tmpRes = await FKApiService.getThreadDetail(tid: tid, page: 1);
      thread = tmpRes.thread;
    }
    final requestSort = sort ?? sortStr;
    final requestLimit = limitUid ?? (zklz ? thread?.authorid : 0);

    final res = await FKApiService.getThreadDetail(
        tid: tid, page: page, sort: requestSort, limitUid: requestLimit);
    if (page == 1) {
      if (res.thread != null) {
        thread = res.thread;
      }
      commmentList = [];
      goodCommentList = [];
    }
    final cList = res.comments;
    final gList = res.goodComments;
    if (cList != null && cList.isNotEmpty) {
      commmentList.addAll(cList);
    }
    if (gList != null && gList.isNotEmpty) {
      goodCommentList.addAll(gList);
    }
    final totalP = res.totalpage ?? 0;
    if (totalP > 0) {
      totalPage = totalP;
      floatController.totalPage = totalP;
    }
    totalreplies = res.totalreplies ?? 0;

    hasNext = res.hasnext ?? false;
    currentPage = page;
    floatController.currentPage = page;

    if (sortStr != requestSort) {
      sortStr = requestSort;
      await FKPreference.setStringForKey(
          FKPreference.threadDetailSort, requestSort);
    }
    if (requestLimit != null && requestLimit == thread?.authorid) {
      zklz = true;
    } else {
      zklz = false;
    }
    if (thread == null) {
      apiMsg = res.msg;
    }
  }

  Future<void> _initSortIfNeed() async {
    if (sortStr.isNotEmpty) {
      return;
    }
    String? str =
        await FKPreference.stringForKey(FKPreference.threadDetailSort);
    if (str == null || str.isEmpty) {
      str = 'asc';
      await FKPreference.setStringForKey(FKPreference.threadDetailSort, str);
    }
    _sortStr = str;
  }

  Future<void> changeSortIfNeed() async {
    final newSort = sortStr == 'asc' ? 'desc' : 'asc';

    await getThreadDataWithPage(1, sort: newSort);
    await reloadCommentHtml();
    await webController
        ?.evaluateJavascript("HTMLLabelScroll('#reply-header','0');");
    await reloadSortForWeb();
  }

  Future<void> changeReplyLzIfNeed() async {
    final limitUid = zklz ? 0 : thread?.authorid;
    await getThreadDataWithPage(1, limitUid: limitUid);
    await reloadCommentHtml();
    await reloadZklzForWeb();
  }

  Future<void> reloadCommentHtml() async {
    final threadModel = thread;
    if (threadModel == null) {
      throw '数据错误，帖子不存在';
    }

    String commentHtml = '';
    if (commmentList.isNotEmpty) {
      commentHtml = await FKDetailLoadTool.loadRepliesHtmlWithCommentList(
          thread: threadModel,
          list: commmentList,
          currenPage: 1,
          idIndex: 0,
          isThread: true,
          isGoodReply: false,
          isWifi: false);
      if (commentHtml.isNotEmpty) {
        commentHtml = commentHtml.replaceAll('"', '\\"');
        commentHtml = commentHtml.replaceAll('\r', '');
        commentHtml = commentHtml.replaceAll('\n', '');
        commentHtml = commentHtml.replaceAll("'", "\\'");
      }
    } else {
      //不隐藏
      commentHtml = ' ';
    }

    //精彩评论
    String goodHtml = '';
    if (goodCommentList.isNotEmpty) {
      goodHtml = await FKDetailLoadTool.loadRepliesHtmlWithCommentList(
          thread: threadModel,
          list: goodCommentList,
          currenPage: 1,
          idIndex: 0,
          isThread: true,
          isGoodReply: true,
          isWifi: false);
      if (goodHtml.isNotEmpty) {
        goodHtml = goodHtml.replaceAll('"', '\\"');
        goodHtml = goodHtml.replaceAll('\r', '');
        goodHtml = goodHtml.replaceAll('\n', '');
        goodHtml = goodHtml.replaceAll("'", "\\'");
      }
    }
    final jsString = """reloadComment('$commentHtml', '$goodHtml', '0');""";
    await webController?.evaluateJavascript(jsString);

    if (commmentList.isEmpty) {
      if (zklz) {
        await webController
            ?.evaluateJavascript('commentListEmptyShow("楼主暂时没有评论");');
      } else {
        await webController
            ?.evaluateJavascript('commentListEmptyShow("暂无评论");');
      }
    } else {
      await webController?.evaluateJavascript('commentListEmptyShow("");');
    }
  }

  Future<void> reloadSortForWeb() async {
    await webController?.evaluateJavascript("changeSort('$sortStr');");
  }

  Future<void> reloadZklzForWeb() async {
    await webController
        ?.evaluateJavascript("changeLzStatus('${zklz ? '1' : '0'}');");
  }

  void updateScrollViewDidScroll(int x, int y) {
    offsetY = y;
    floatController.showTop = y >= ScreenUtil().screenHeight;
  }
}
